A_MeasureIn();

IF (fDistance<>0) AND (fVelocity=0) THEN       // param error 
			
	_bParamError:=TRUE;		
	nErrorID:=30098;
	RETURN;
END_IF
