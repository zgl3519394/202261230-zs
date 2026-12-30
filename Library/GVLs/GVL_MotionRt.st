VAR_GLOBAL
	/// 交通管理器（单实例）。每个快周期由第一个被调用的 FTS_NCGenerator 触发一次
	fbManager: FB_TrafficManager;
END_VAR

 // Written only by the NC task, before the first axis of a round.
 VAR_GLOBAL
     // 由 PLC 在整轮 NC 前写入。ZoneMask 位 z-1 对应第 z 行，ZoneLength 是整圈周长。
     ZoneEnable, ZoneInvalid : BOOL;
     ZoneMask : DWORD;
     ZoneCount, ZoneRoad : UINT;
     ZoneLength, ZoneClearance : LREAL;
     // ZoneFirst 为起点，ZoneSpan 为沿正方向的分区长度，单位 µm。
     ZoneFirst, ZoneSpan : ARRAY[1..20] OF LREAL;
     // 按轴反馈命中掩码、最近边界剩余距离和几何校验故障。
     ZoneHit : ARRAY[1..GVL_MC.MAX_MOVER] OF DWORD;
     ZoneRemaining : ARRAY[1..GVL_MC.MAX_MOVER] OF LREAL;
     ZoneFault : ARRAY[1..GVL_MC.MAX_MOVER] OF BOOL;
 END_VAR
VAR_GLOBAL
    // Count NC cycles where the boundary would previously have aborted Stop/Halt.
    // 累计触边时保留 STOP 或 HALT 的规划周期数，到 UDINT 上限后保持。
    ZoneBrakeCycles : ARRAY[1..GVL_MC.MAX_MOVER] OF UDINT;
END_VAR
