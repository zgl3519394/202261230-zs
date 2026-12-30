bError := TRUE;
nErrorID := _nFailId;
bBusy := FALSE;
bActive := FALSE;
_nState := 2;
stAxis.stAxisStatus.bError := TRUE;
stAxis.stAxisStatus.nErrorId := _nFailId;
stAxis.stPLCTONC.eCommand := E_Command.COMMAND_IDLE;
