
_fbMoveVelocity(
	stAxis:=stSlaveAxis , 
	bExecute:=_bVeloExecute , 
	bCollsionNotValid:= TRUE, 
	fVelocity:=_fGearRatio*stMasterAxis.stPLCTONC.fTargetVelocity , 
	fAcceleration:=_fAcc , 
	fDeceleration:=_fDec, 
	fJerk:= , 
	fGap:= , 
	eDirection:=_eDirection , 
	bInVelocity=> , 
	bActive=> , 
	bBusy=> , 
	bCommandAborted=> , 
	bError=> , 
	nErrorID=> );
