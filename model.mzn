% Meridian Logistics night-shift assignment
% Instance token: FG-3E780554E1
% Explicit job identifiers: J1 J2 J3 J4 J5 J6 J7 J8 J9 J10 J11 J12 J13 J14 J15 J16 J17 J18
% Explicit line identifiers: M1 M2 M3 M4 M5 M6
% MiniZinc constraint optimization model; solve with a MiniZinc solver.

int: N = 18;
int: L = 6;
set of int: JOBS = 1..N;
set of int: LINES = 1..L;

array[JOBS] of string: job_name =
  ["J1","J2","J3","J4","J5","J6","J7","J8","J9",
   "J10","J11","J12","J13","J14","J15","J16","J17","J18"];
array[LINES] of string: line_name = ["M1","M2","M3","M4","M5","M6"];

array[JOBS, LINES] of int: cost = array2d(1..18, 1..6, [
  7,10,13,11,11,2,
  1,8,13,9,10,8,
  8,13,3,13,13,9,
  7,7,10,12,10,2,
  1,10,10,7,11,13,
  1,7,9,9,11,12,
  1,9,13,8,9,13,
  9,11,9,2,8,11,
  13,9,8,2,13,12,
  10,9,13,1,8,7,
  12,7,2,13,12,8,
  9,8,11,7,3,11,
  10,2,11,13,9,11,
  1,2,8,10,12,10,
  13,9,7,7,8,3,
  8,9,7,9,2,8,
  8,3,11,12,13,11,
  7,11,3,12,13,13
]);

array[JOBS, LINES] of bool: cleared = array2d(1..18, 1..6, [
  true,false,false,false,false,true,
  true,false,true,false,true,false,
  true,false,true,false,false,false,
  true,false,false,true,true,true,
  true,false,false,true,true,false,
  true,false,true,true,false,true,
  true,true,false,true,false,true,
  true,true,true,true,false,false,
  true,false,false,true,false,true,
  false,true,true,true,false,false,
  false,true,true,false,false,false,
  false,false,false,false,true,true,
  false,true,false,false,false,true,
  true,true,true,true,false,false,
  true,true,false,true,false,true,
  false,true,true,true,true,false,
  false,true,false,false,true,true,
  true,false,true,false,false,true
]);

% line[j] is the selected packing line for job j.
array[JOBS] of var LINES: line;

constraint forall(j in JOBS)(cleared[j, line[j]]);

% Capacity: no line has more than four jobs.
constraint forall(m in LINES)(
  sum(j in JOBS)(bool2int(line[j] = m)) <= 4
);

% Audit staffing: M2 must have exactly three jobs.
constraint sum(j in JOBS)(bool2int(line[j] = 2)) = 3;

% Separation pairs: the two jobs in each pair cannot share a line.
constraint line[14] != line[9];
constraint line[1] != line[12];
constraint line[15] != line[3];
constraint line[6] != line[8];
constraint line[10] != line[11];

% Strict tier precedence: lower line number means higher priority.
constraint line[18] < line[10];
constraint line[17] < line[8];
constraint line[11] < line[9];
constraint line[13] < line[11];

var int: objective =
  sum(j in JOBS)(cost[j, line[j]]);

solve minimize objective;

output [
  "{""objective"":", show(objective), ", ""assignment"": {",
  concat([
    "\"" ++ "J" ++ show(j) ++ "\": \"" ++ "M" ++ show(line[j]) ++
    "\"" ++ (if j < N then ", " else "" endif)
    | j in JOBS
  ]),
  "}}"
];
