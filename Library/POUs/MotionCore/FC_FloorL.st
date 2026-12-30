FUNCTION FC_FloorL : LREAL
VAR_INPUT
	fX: LREAL;
END_VAR
VAR
	_fT: LREAL;
END_VAR
_fT := FTS_LTrunc(fX);
IF fX < 0 AND _fT <> fX THEN
	_fT := _fT - 1;
END_IF
FC_FloorL := _fT;
