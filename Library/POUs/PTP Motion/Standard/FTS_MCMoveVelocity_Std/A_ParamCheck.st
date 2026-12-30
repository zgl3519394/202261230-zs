
A_MeasureIn();

IF (fVelocity=0) THEN       // param error 
		_bParamError:=TRUE;
		nErrorID:=30108;
		return;
 END_IF
