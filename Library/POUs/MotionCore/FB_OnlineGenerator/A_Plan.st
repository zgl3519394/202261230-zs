_bEmg := FALSE;
_bLimited := FALSE;
IF _bHoldOneCycle THEN
	// 框架刚切换：本周期屏障仍是旧框架数据，保持静止一个周期
	_bHoldOneCycle := FALSE;
	_fV := 0;
	_fA := 0;
	RETURN;
END_IF

_fDecUse := _fDec;
IF _fDecUse <= 0 THEN
	_fDecUse := stAxis.stAxisParam.stDynamicDefault.fDefaultDeceleration;
END_IF
IF _fDecUse <= 0 THEN
	_fDecUse := 5000000;
END_IF
IF stAxis.stAxisStatus.bError OR stExt.stStatus.bTrackFault THEN
	// 轴错误 / 跟随误差超限（交通管理器本周期给出）：以急停减速度停下，当前指令中止
	IF _bCmdActive THEN
		stExt.stStatus.nAbortSeq := _nLatchedSeq;
	END_IF
	_bCmdActive := FALSE;
	_fDecUse := _fDecUse * _fDecEmgRatio;
END_IF

// 运动方向
IF _fV > 0 THEN
	_nSig := 1;
ELSIF _fV < 0 THEN
	_nSig := -1;
ELSIF _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_POSITION THEN
	IF _fTargetS - _fS > cEps THEN
		_nSig := 1;
	ELSIF _fTargetS - _fS < -cEps THEN
		_nSig := -1;
	ELSE
		_nSig := 0;
	END_IF
ELSIF _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_VELOCITY THEN
	_nSig := _nVelDirS;
ELSE
	_nSig := 0;
END_IF

_bSAct := _fJerk > 0 AND _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_POSITION;
_fU := ABS(_fV);
_fUn := 0;
IF _nSig <> 0 THEN
	// 屏障：停止点不得越过。自身前沿取原始规划位置；实际位置超前规划超过残差容差时才改用实际位置。
	// 容差内的超前（停车时的伺服过冲、反馈噪声）已由 fMargin 覆盖；不留容差时，低速贴近屏障会因几微米的超前
	// 被判成需要急减速（仿真：窗口 0/1 时排队每次都触发，单周期约 9 m/s2）
	_fFront := _fS;
	_fTolSelf := GVL_Motion.stParam.fResTol + ABS(_fOutV) * GVL_Motion.stParam.fResTolTime;
	IF _nSig > 0 THEN
		IF stExt.stStatus.bActValid THEN
			_fFront := MAX(_fS, stExt.stStatus.fActS - _fTolSelf);
		END_IF
		_fDB := stExt.stStatus.fBarrierPos - _fFront;
	ELSE
		IF stExt.stStatus.bActValid THEN
			_fFront := MIN(_fS, stExt.stStatus.fActS + _fTolSelf);
		END_IF
		_fDB := _fFront - stExt.stStatus.fBarrierNeg;
	END_IF
    // Zone check is independent of the real neighbour and bNoCollision.
     // 独立计算分区约束。即使未找到前车或关闭普通车距防撞，仍检查封锁边界。
     IF GVL_MotionRt.ZoneEnable THEN
         _za := DWORD_TO_UINT(stAxis.stNcTOPLC.nAxisId);
         _zhits := 0;
         _zmin := GVL_Motion.cBig;
         _zbad := GVL_MotionRt.ZoneInvalid;
         IF GVL_MotionRt.ZoneMask <> 0 THEN
             _zx := stAxis.stCodToNCParam.fActualPos;
             _zh := ABS(stAxis.stAxisParam.fClampLength) * 0.5;
             _zk := FC_FrameFind(stFrame := _stFrame, nRoadId := GVL_MotionRt.ZoneRoad);
             // 只支持周期一致的单段环线。先把实际位置映射到当前规划路径的同一圈。
             IF NOT _stFrame.bCyclic OR _stFrame.nSegCount <> 1 OR _zk <> 1
                 OR _stFrame.fPeriod <> GVL_MotionRt.ZoneLength
                 OR stAxis.stCodToNCParam.nRoadID <> GVL_MotionRt.ZoneRoad
                 OR NOT (_zx >= 0 AND _zx < _stFrame.fPeriod AND _zh >= 0)
                 OR GVL_MotionRt.ZoneCount < 1 OR GVL_MotionRt.ZoneCount > 20 THEN
                 _zbad := TRUE;
             ELSIF NOT FC_RoadToS(stFrame := _stFrame, nRoadId := GVL_MotionRt.ZoneRoad,
                 fPos := _zx, fRefS := _fS, fS => _zs) THEN
                 _zbad := TRUE;
             ELSE
                 // 运动方向与路段方向共同决定从哪侧接近封锁区。
                 _zforward := _nSig * _stFrame.aSeg[1].fSign > 0;
                 FOR _zi := 1 TO GVL_MotionRt.ZoneCount DO
                     _zbit := SHL(DWORD#1,_zi - 1);
                     IF (GVL_MotionRt.ZoneMask AND _zbit) <> 0 THEN
                         _zd := FC_ZoneDistance(x := _zx, first := GVL_MotionRt.ZoneFirst[_zi],
                             span := GVL_MotionRt.ZoneSpan[_zi], period := _stFrame.fPeriod,
                             halfBody := _zh, clearance := GVL_MotionRt.ZoneClearance,
                             forward := _zforward, occupied => _zinside);
                         // 若内部轨迹或已输出设定超前于反馈，再扣除较大的超前量。同距边界同时记位。
                         _zd := MAX(0.0, _zd - MAX(0.0, _nSig * (_fS - _zs), _nSig * (_fOutS - _zs)));
                         IF _zd < _zmin THEN _zhits := _zbit; _zmin := _zd;
                         ELSIF _zd = _zmin THEN _zhits := _zhits OR _zbit; END_IF
                     END_IF
                 END_FOR
             END_IF
         END_IF
         IF _zbad THEN _zmin := 0; END_IF
         GVL_MotionRt.ZoneFault[_za] := _zbad;
         GVL_MotionRt.ZoneRemaining[_za] := _zmin;
         // 车距与区域边界取更小的可用距离。几何无效时边界距离压为零。
         _fDB := MIN(_fDB, _zmin);
         IF _zbad OR (_zhits <> 0 AND _zmin <= 0.5) THEN
             // Keep the braking command alive until A_Output publishes nDoneSeq.
             // The barrier distance above continues to constrain every command.
             // 触边时保留 STOP 和 HALT 直到输出完成序号，其他活动命令中止，避免停止功能块一直等不到完成。
             IF _bCmdActive AND (_stCmd.eType = E_McCmdType.MCMD_STOP
                 OR _stCmd.eType = E_McCmdType.MCMD_HALT) THEN
                 IF GVL_MotionRt.ZoneBrakeCycles[_za] < UDINT#4294967295 THEN
                     GVL_MotionRt.ZoneBrakeCycles[_za] := GVL_MotionRt.ZoneBrakeCycles[_za] + 1;
                 END_IF
             ELSE
                 IF _bCmdActive THEN stExt.stStatus.nAbortSeq := _nLatchedSeq; END_IF
                 _bCmdActive := FALSE;
                 _bSAct := FALSE;
             END_IF
             GVL_MotionRt.ZoneHit[_za] := GVL_MotionRt.ZoneHit[_za] OR _zhits;
         END_IF
     END_IF
 	IF _bSAct THEN
		_fUn := M_PlanS();
	ELSE
		_fUn := M_PlanT();
	END_IF
	_fUn := MAX(_fUn, 0);
END_IF

_fVLast := _fV;
_fV := INT_TO_LREAL(_nSig) * _fUn;
_fS := _fS + _fV * _dt;
IF _nSig = 0 THEN
	_fA := 0;
ELSIF NOT _bSAct THEN
	_fA := (_fV - _fVLast) / _dt;
END_IF
IF _bCmdActive AND _stCmd.eType = E_McCmdType.MCMD_POSITION THEN
	IF ABS(_fTargetS - _fS) < cEps AND _fUn <= _fDecUse * _dt THEN
		_fS := _fTargetS;
	END_IF
END_IF
IF _bSAct AND ABS(_fTargetS - _fS) <= cEps AND ABS(_fV) <= _fJerk * _dt * _dt THEN
	// S 型落地：剩余速度已小于一个周期的加加速度增量
	_fS := _fTargetS;
	_fV := 0;
	_fA := 0;
END_IF
IF _fV = _fVLast THEN
	IF _nConstVel < 16#FFFFFFF THEN
		_nConstVel := _nConstVel + 1;
	END_IF
ELSE
	_nConstVel := 0;
END_IF
IF _bEmg THEN
	stExt.stStatus.nEmgCount := stExt.stStatus.nEmgCount + 1;
END_IF
