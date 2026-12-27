param([Parameter(Mandatory=$true)][string]$Executable,[Parameter(Mandatory=$true)][string]$Client,[Parameter(Mandatory=$true)][string]$Keys,[string]$Output="$env:TEMP\pogranicze-openm2-probe")
$ErrorActionPreference='Stop'
foreach($p in @($Executable,$Keys,(Join-Path $Client 'pack'))){if(!(Test-Path -LiteralPath $p)){throw "Missing input: $p"}}
if(Test-Path -LiteralPath $Output){throw 'Choose a new output directory'}
New-Item -ItemType Directory -Path $Output | Out-Null
& $Executable --help
if($LASTEXITCODE -ne 0){throw 'CLI failed'}
& $Executable content import --client $Client --keys $Keys --out (Join-Path $Output 'content')
if($LASTEXITCODE -ne 0){throw 'Content import failed'}
Get-ChildItem -LiteralPath $Output -Recurse -File | Select-Object FullName,Length | Export-Csv (Join-Path $Output 'inventory.csv') -NoTypeInformation
Write-Host "Content inventory saved in $Output. No game assets uploaded."
