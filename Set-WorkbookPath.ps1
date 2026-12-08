param([string]$WorkbookPath = (Join-Path $PSScriptRoot 'US Flights Jan 2026 - Model Tables.xlsx'))
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $WorkbookPath -PathType Leaf)) { throw "Workbook not found: $WorkbookPath. Supply -WorkbookPath with the full Excel path." }
$resolved = (Resolve-Path -LiteralPath $WorkbookPath).Path
$modelPath = Join-Path $PSScriptRoot 'AEROVISION.SemanticModel\model.bim'
$model = Get-Content -LiteralPath $modelPath -Raw -Encoding UTF8 | ConvertFrom-Json
$p = @($model.model.expressions | Where-Object { $_.name -eq 'pWorkbookPath' })
if ($p.Count -ne 1) { throw 'Workbook parameter not found or ambiguous.' }
$mPath = $resolved.Replace('"','""')
$p[0].expression = @('"' + $mPath + '" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true]')
$json = $model | ConvertTo-Json -Depth 100
[System.IO.File]::WriteAllText($modelPath, $json, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Workbook path configured: $resolved" -ForegroundColor Green
