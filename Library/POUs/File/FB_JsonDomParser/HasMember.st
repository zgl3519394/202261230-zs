METHOD HasMember:BOOL
VAR_INPUT value:SJsonValue;key:STRING(255);END_VAR
HasMember:=FindMember(value,key)<>0;
