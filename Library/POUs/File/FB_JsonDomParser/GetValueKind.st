METHOD GetValueKind:UINT
VAR_INPUT value:SJsonValue;END_VAR
VAR id:UDINT;END_VAR
GetValueKind:=0;id:=ValidateHandle(value);IF id<>0 THEN GetValueKind:=_nodes[id].kind;END_IF
