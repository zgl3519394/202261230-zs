FUNCTION FC_ZoneDistance : LREAL
 // 输入和返回距离均为 µm。occupied 表示车体接触，返回距离还扣除了额外余量。
 VAR_INPUT
     x, first, span, period, halfBody, clearance : LREAL;
     forward : BOOL;
 END_VAR
 VAR_OUTPUT
     occupied : BOOL;
 END_VAR
 VAR
     rel, gap : LREAL;
 END_VAR
// Directed distance to entry in Road coordinates. Never wrap negative clearance.
 // 参数非法时保留占用、零距离。先判车体是否已接触，再计算区外剩余距离。
 occupied := TRUE;
 FC_ZoneDistance := 0;
 IF NOT (period > 0 AND first >= 0 AND first < period AND span > 0 AND span <= period
     AND x >= 0 AND x < period AND halfBody >= 0 AND clearance >= 0) THEN RETURN; END_IF
 // 把分区入口移到原点，rel 为沿正方向量出的环上距离。
 rel := x - first;
 IF rel < 0 THEN rel := rel + period; END_IF
 occupied := rel <= span + halfBody OR period - rel <= halfBody;
 IF occupied THEN RETURN; END_IF
 // 正向取到下次入口的距离，反向取到区尾的距离。扣减后下限为零，不能回绕成一整圈。
 IF forward THEN gap := period - rel; ELSE gap := rel - span; END_IF
 FC_ZoneDistance := MAX(0.0, gap - halfBody - clearance);
