IF (fTorque>5000)THEN 
    _fTorque:=5000; 
ELSIF (fTorque<-5000)THEN
	_fTorque:=-5000; 
ELSE
	_fTorque:=fTorque; 
END_IF

IF (fTorqueRamp>5000)THEN 
	_fTorqueRamp:=5000;
ELSE
	_fTorqueRamp:=ABS(fTorqueRamp);
END_IF
