bError := TRUE;
nErrorID := _nFailId;
bBusy := FALSE;
_nState := 3;
stAxis.stAxisStatus.bError := TRUE;
stAxis.stAxisStatus.nErrorId := _nFailId;
stAxis.stPLCTONC.eCommand := E_Command.COMMAND_IDLE;
