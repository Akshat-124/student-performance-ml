$ErrorActionPreference = 'Stop'

function Escape-PdfText([string]$s) {
  $s = $s -replace '\\','\\\\'
  $s = $s -replace '\(','\\('
  $s = $s -replace '\)','\\)'
  return $s
}

$lines = @(
  @{font='F2'; size=18; text='App Summary - Student Performance Prediction System'; gap=18},
  @{font='F1'; size=9; text='Evidence source: app.py and repository file listing only.'; gap=16},

  @{font='F2'; size=12; text='What it is'; gap=14},
  @{font='F1'; size=10; text='A Streamlit web app that predicts a student''s final score (G3) using a RandomForestRegressor'; gap=12},
  @{font='F1'; size=10; text='trained from the local student dataset. It also labels performance as Excellent, Average,'; gap=12},
  @{font='F1'; size=10; text='or Needs Improvement.'; gap=15},

  @{font='F2'; size=12; text='Who it''s for'; gap=14},
  @{font='F1'; size=10; text='Primary persona: educators or student-support staff who want a quick, interactive'; gap=12},
  @{font='F1'; size=10; text='estimate of student performance.'; gap=15},

  @{font='F2'; size=12; text='What it does'; gap=14},
  @{font='F1'; size=10; text='- Loads student-por.csv (semicolon-delimited) and removes duplicate rows.'; gap=12},
  @{font='F1'; size=10; text='- Displays the dataset in the app UI for quick inspection.'; gap=12},
  @{font='F1'; size=10; text='- One-hot encodes categorical fields with pandas.get_dummies().' ; gap=12},
  @{font='F1'; size=10; text='- Uses all encoded features except G3 and trains a random forest model.'; gap=12},
  @{font='F1'; size=10; text='- Collects user inputs for age, study time, absences, G1, and G2.'; gap=12},
  @{font='F1'; size=10; text='- Builds a new encoded student row and predicts final score on button click.'; gap=12},
  @{font='F1'; size=10; text='- Shows both numeric prediction and a performance band by thresholds.'; gap=15},

  @{font='F2'; size=12; text='How it works (architecture)'; gap=14},
  @{font='F1'; size=10; text='- UI layer: Streamlit components (title, dataframe, inputs, button, status messages).'; gap=12},
  @{font='F1'; size=10; text='- Data layer: local CSV file (student-por.csv) loaded with pandas at startup.'; gap=12},
  @{font='F1'; size=10; text='- Preprocessing layer: duplicate removal and one-hot encoding in-memory.'; gap=12},
  @{font='F1'; size=10; text='- Model layer: RandomForestRegressor trained in-process each app run/session.'; gap=12},
  @{font='F1'; size=10; text='- Inference flow: seed from first encoded row, overwrite selected features, predict.'; gap=12},
  @{font='F1'; size=10; text='- External API/database/background services: Not found in repo.'; gap=12},
  @{font='F1'; size=10; text='- Model persistence/versioning/monitoring pipeline: Not found in repo.'; gap=15},

  @{font='F2'; size=12; text='How to run (minimal)'; gap=14},
  @{font='F1'; size=10; text='- From repo root: pip install streamlit pandas scikit-learn'; gap=12},
  @{font='F1'; size=10; text='- Start the app: streamlit run app.py'; gap=12},
  @{font='F1'; size=10; text='- Open the local Streamlit URL shown in terminal and use the input controls.'; gap=12},
  @{font='F1'; size=10; text='- Dependency lockfile or official setup doc: Not found in repo.'; gap=12}
)

$y = 810
$ops = New-Object System.Collections.Generic.List[string]
$ops.Add('BT')
$ops.Add('1 0 0 1 50 0 Tm')

foreach($ln in $lines){
  $escaped = Escape-PdfText $ln.text
  $ops.Add('/' + $ln.font + ' ' + $ln.size + ' Tf')
  $ops.Add('50 ' + $y + ' Td (' + $escaped + ') Tj')
  $ops.Add('1 0 0 1 0 0 Tm')
  $y -= $ln.gap
}

$ops.Add('ET')
$streamText = ($ops -join "`n") + "`n"
$streamBytes = [System.Text.Encoding]::ASCII.GetBytes($streamText)
$streamLen = $streamBytes.Length

$obj1 = "1 0 obj`n<< /Type /Catalog /Pages 2 0 R >>`nendobj`n"
$obj2 = "2 0 obj`n<< /Type /Pages /Kids [3 0 R] /Count 1 >>`nendobj`n"
$obj3 = "3 0 obj`n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 4 0 R /F2 6 0 R >> >> /Contents 5 0 R >>`nendobj`n"
$obj4 = "4 0 obj`n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>`nendobj`n"
$obj5a = "5 0 obj`n<< /Length $streamLen >>`nstream`n"
$obj5b = "endstream`nendobj`n"
$obj6 = "6 0 obj`n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>`nendobj`n"

$parts = @()
$parts += [System.Text.Encoding]::ASCII.GetBytes("%PDF-1.4`n")
$offsets = New-Object System.Collections.Generic.List[int]

function Add-Obj([byte[]]$bytes, [ref]$partsRef, [ref]$offsetRef) {
  $current = 0
  foreach($p in $partsRef.Value){ $current += $p.Length }
  $offsetRef.Value.Add($current)
  $partsRef.Value += ,$bytes
}

Add-Obj ([System.Text.Encoding]::ASCII.GetBytes($obj1)) ([ref]$parts) ([ref]$offsets)
Add-Obj ([System.Text.Encoding]::ASCII.GetBytes($obj2)) ([ref]$parts) ([ref]$offsets)
Add-Obj ([System.Text.Encoding]::ASCII.GetBytes($obj3)) ([ref]$parts) ([ref]$offsets)
Add-Obj ([System.Text.Encoding]::ASCII.GetBytes($obj4)) ([ref]$parts) ([ref]$offsets)
Add-Obj ([System.Text.Encoding]::ASCII.GetBytes($obj5a)) ([ref]$parts) ([ref]$offsets)
Add-Obj ($streamBytes) ([ref]$parts) ([ref]$offsets)
Add-Obj ([System.Text.Encoding]::ASCII.GetBytes($obj5b)) ([ref]$parts) ([ref]$offsets)
Add-Obj ([System.Text.Encoding]::ASCII.GetBytes($obj6)) ([ref]$parts) ([ref]$offsets)

$startxref = 0
foreach($p in $parts){ $startxref += $p.Length }

$xref = "xref`n0 7`n0000000000 65535 f `n"
$objectStarts = @($offsets[0],$offsets[1],$offsets[2],$offsets[3],$offsets[4],$offsets[7])
foreach($ofs in $objectStarts){
  $xref += ('{0:0000000000} 00000 n ' -f $ofs) + "`n"
}

$trailer = "trailer`n<< /Size 7 /Root 1 0 R >>`nstartxref`n$startxref`n%%EOF`n"
$parts += [System.Text.Encoding]::ASCII.GetBytes($xref)
$parts += [System.Text.Encoding]::ASCII.GetBytes($trailer)

$total = 0
foreach($p in $parts){ $total += $p.Length }
$all = New-Object byte[] $total
$pos = 0
foreach($p in $parts){
  [Array]::Copy($p, 0, $all, $pos, $p.Length)
  $pos += $p.Length
}

$out = 'output/pdf/app_summary_one_page.pdf'
[System.IO.File]::WriteAllBytes((Join-Path (Get-Location) $out), $all)
Write-Output $out
