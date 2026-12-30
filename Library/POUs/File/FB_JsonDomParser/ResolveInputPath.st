METHOD PRIVATE ResolveInputPath:STRING(255)
VAR_INPUT requested:STRING;END_VAR
ResolveInputPath:=requested;
IF NOT GVL_FTSJsonPaths.enableCanonicalRedirect THEN RETURN;END_IF
IF requested='//config/system_config.json' THEN ResolveInputPath:=requested;
END_IF
