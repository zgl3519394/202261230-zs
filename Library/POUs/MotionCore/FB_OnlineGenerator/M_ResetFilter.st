METHOD M_ResetFilter
VAR_INPUT
	fVal: LREAL;
END_VAR
VAR
	_k: UINT;
END_VAR
FOR _k := 0 TO GVL_Motion.cMaxWin - 1 DO
	_aBuf[_k] := fVal;
END_FOR
_fBufSum := fVal * UINT_TO_LREAL(_nWin);
_nBufIdx := 0;
_fOutS := fVal;
_fOutSPrev := fVal;
_fOutV := 0;
_fOutVPrev := 0;
_fOutA := 0;
_fSLastFilt := fVal;
_nSettle := _nWin;
