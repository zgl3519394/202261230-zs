TYPE ST_PathSegment :
STRUCT
	nPointNum: UDINT;
	fTotalTime: LREAL;
	fTa: LREAL;
	fTv: LREAL;
	fTd: LREAL;
	fTj1: LREAL;
	fTj2: LREAL;
	fStartVelo: LREAL;
	fExpVelo: LREAL;
	fEndVelo: LREAL;
	fAccleration: LREAL;
	fDeceleration: LREAL;
	fbJerk: LREAL;
	fStartPos: LREAL;
	fEndPos: LREAL;
	fStartAcc: LREAL;
	fEndAcc: LREAL;
	fJmax: LREAL;
	fJmin: LREAL;
	fMasterStartPos: LREAL;
	fMasteEndPos: LREAL;
END_STRUCT
END_TYPE
