FUNCTION MEMSET:UDINT
VAR_INPUT 
	destAddr:POINTER TO BYTE;
	fillByte:BYTE;
	n:UDINT;
END_VAR
SysMem.SysMemSet(destAddr, fillByte, n);

MEMSET:=n;
