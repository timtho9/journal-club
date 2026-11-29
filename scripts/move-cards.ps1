# Moves the issues imported from WeKan to their columns on the "Journal Club" board.
# Run:  powershell -ExecutionPolicy Bypass -File "$HOME\Downloads\move-cards.ps1"
# Plain ASCII on purpose, so the download works with any PowerShell encoding.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Owner = 'timtho9'; $Repo = 'journal-club'

$projects = (gh project list --owner $Owner --format json | ConvertFrom-Json).projects
$proj = $projects | Where-Object { $_.title -eq 'Journal Club' } | Select-Object -First 1
if (-not $proj) { throw "No project called 'Journal Club' found for $Owner. Projects: $($projects.title -join ', ')" }
$N = $proj.number; $PID_ = $proj.id
Write-Host "Board: Journal Club (#$N)"

$fields = (gh project field-list $N --owner $Owner --format json | ConvertFrom-Json).fields
$status = $fields | Where-Object { $_.name -eq 'Status' }
$presenter = $fields | Where-Object { $_.name -eq 'Presenter' }
$opt = @{}; foreach ($o in $status.options) { $opt[$o.name] = $o.id }
# The board calls this column "Present"; accept either name.
if (-not $opt.ContainsKey('Presented') -and $opt.ContainsKey('Present')) { $opt['Presented'] = $opt['Present'] }
foreach ($need in 'To present','Presented','Rejected') {
  if (-not $opt.ContainsKey($need)) { throw "Status has no option '$need'. Options are: $($status.options.name -join ', ')" }
}

$items = (gh project item-list $N --owner $Owner --format json --limit 1000 | ConvertFrom-Json).items
$itemFor = @{}; foreach ($it in $items) { if ($it.content.number) { $itemFor[[int]$it.content.number] = $it.id } }

$data = @"
22;To present;
23;To present;
24;To present;
25;To present;
26;To present;
27;To present;
29;To present;
30;To present;
31;To present;
32;To present;
33;To present;
34;To present;
35;To present;
36;To present;
37;To present;
38;To present;
39;To present;
40;To present;
41;To present;Valeriya Zelenkova
42;To present;
43;To present;
44;To present;
45;To present;
46;To present;
47;To present;
48;To present;
49;To present;
50;To present;Tim Eric Th{oe}rner
51;To present;
52;To present;
53;To present;
54;To present;
55;To present;
56;To present;
57;To present;
58;To present;
59;To present;
70;Presented;Valeriya Zelenkova
71;Presented;
72;Presented;
73;Presented;
74;Presented;
75;Presented;
76;Presented;
77;Presented;
78;Presented;
79;Presented;Dan Qi Priscilla Oh
80;Presented;
81;Presented;
82;Presented;
83;Presented;
84;Presented;Jannik Wette
85;Presented;
86;Presented;Riyansha Arora
87;Presented;
88;Presented;
89;Presented;
90;Presented;
91;Presented;
92;Presented;
93;Presented;
94;Presented;
95;Presented;Valeriya Zelenkova
96;Presented;
97;Presented;
98;Presented;
99;Presented;Eric Drebitz
100;Presented;
101;Presented;
102;Presented;
103;Presented;
104;Presented;
105;Presented;
106;Presented;
107;Presented;
108;Presented;Lam Bui
109;Presented;Valeriya Zelenkova
110;Presented;
111;Presented;
112;Presented;
113;Presented;Maria E. Domingo Gil
114;Presented;
115;Presented;
116;Presented;
117;Presented;
118;Presented;
119;Presented;
120;Presented;Jannik Wette
121;Presented;
122;Presented;
123;Presented;
124;Presented;
125;Presented;
126;Presented;
127;Presented;
128;Presented;
129;Presented;
130;Presented;
131;Presented;
132;Presented;
133;Presented;
134;Presented;
135;Presented;
136;Presented;
137;Presented;Valeriya Zelenkova
138;Presented;
139;Presented;
140;Presented;
141;Presented;
142;Presented;
143;Presented;
144;Rejected;
145;Rejected;
146;Rejected;
147;Rejected;
148;Rejected;
149;Rejected;
150;Rejected;
151;Rejected;
152;Rejected;
153;Rejected;
154;Rejected;
155;Rejected;
156;Rejected;
157;Rejected;
158;Rejected;
159;Rejected;
160;Rejected;
161;Rejected;
162;Rejected;
163;Rejected;
164;Rejected;
165;Rejected;
166;Rejected;
167;Rejected;
168;Rejected;
169;Rejected;
170;Rejected;
171;Rejected;
172;Rejected;
173;Rejected;
174;Rejected;
175;Rejected;
176;Rejected;
177;Rejected;
178;Rejected;
179;Rejected;
180;Rejected;
"@

$count = @{}; $pres = 0; $failed = @()
foreach ($line in ($data -split "`n")) {
  $line = $line.Trim(); if (-not $line) { continue }
  $num, $st, $who = $line.Split(';')
  if ($who) { $who = $who.Replace('{oe}', [string][char]0xF6) }
  $num = [int]$num
  try {
    $item = $itemFor[$num]
    if (-not $item) {
      $item = gh project item-add $N --owner $Owner --url "https://github.com/$Owner/$Repo/issues/$num" --format json --jq .id
    }
    gh project item-edit --id $item --project-id $PID_ --field-id $status.id --single-select-option-id $opt[$st] | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "item-edit failed" }
    $count[$st] = 1 + [int]$count[$st]
    if ($who -and $presenter) {
      gh project item-edit --id $item --project-id $PID_ --field-id $presenter.id --text $who | Out-Null
      $pres++
    }
    Write-Host "#$num -> $st"
  } catch { $failed += $num; Write-Host "#$num FAILED: $_" -ForegroundColor Red }
}
Write-Host ""
Write-Host "To present: $($count['To present'])  Presented: $($count['Presented'])  Rejected: $($count['Rejected'])  Presenters filled: $pres"
if ($failed) { Write-Host "Failed: $($failed -join ', ')" -ForegroundColor Red } else { Write-Host "All done." -ForegroundColor Green }
