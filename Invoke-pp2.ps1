$__extractedFunctionName = 'pp2'
$__extractedCommandName = 'pp2'
$__extractedScriptPath = $PSCommandPath
$__extractedArgs = @($args)
if ($__extractedArgs -contains '-SelfTest') {
    [pscustomobject]@{
        Function = $__extractedFunctionName
        Command = $__extractedCommandName
        Script = $__extractedScriptPath
        Exists = [bool](Test-Path -LiteralPath $__extractedScriptPath)
        Mode = 'SelfTest'
    } | ConvertTo-Json -Compress
    return
}

function pp2 {
    # ALL 3 ALWAYS RUN - inline steps, no nested dot-source inside called functions
    $profilePath = $PROFILE
    if (-not $profilePath) { $profilePath = "$env:USERPROFILE\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1" }
    $backupPath = "F:\backup\windowsapps\profile\profile.txt"

    # STEP 1 - Copy backup -> $PROFILE (what profile2 does, inlined)
    Write-Host "PS> profile2" -ForegroundColor Cyan
    try {
        if (-not (Test-Path $backupPath)) { throw "Backup not found: $backupPath" }
        Get-Content $backupPath | Set-Content $profilePath -Force
        Write-Host "[OK] profile2 (backup copied to profile)" -ForegroundColor Green
    } catch {
        Write-Host "[ERR] profile2 : $_" -ForegroundColor Red
    }

    # STEP 2 - . $PROFILE
    Write-Host "PS> . `$PROFILE" -ForegroundColor Cyan
    try {
        . $profilePath
        Write-Host "[OK] . `$PROFILE" -ForegroundColor Green
    } catch {
        Write-Host "[ERR] . `$PROFILE : $_" -ForegroundColor Red
    }

    # STEP 3 - ps527
    Write-Host "PS> ps527" -ForegroundColor Cyan
    try {
        $src = "$HOME\Documents\WindowsPowerShell"
        if (Test-Path $src) {
            Get-ChildItem "$src\*profile*.ps1" -File -ErrorAction SilentlyContinue | ForEach-Object {
                $d = $_.FullName -replace 'WindowsPowerShell','PowerShell'
                New-Item (Split-Path $d) -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null
                Copy-Item $_ $d -Force -ErrorAction SilentlyContinue
            }
        }
        Write-Host "[OK] ps527" -ForegroundColor Green
    } catch {
        Write-Host "[ERR] ps527 : $_" -ForegroundColor Red
    }
}

& $__extractedCommandName @__extractedArgs