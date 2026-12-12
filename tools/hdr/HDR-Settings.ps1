# HDR settings for the Faceoff fork build nhl27-hilals.
# Faceoff's own window has no HDR page, so this small window edits the build's cfgGlobal.json for you.
# Start it with "HDR Settings.cmd". Changes apply the next time you start the game.
param([switch]$SelfTest, [string]$TestFile)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

# ---- reading and editing cfgGlobal.json as text (keeps the file's layout) ----------------------------------------

function Get-EnvValue([string]$text, [string]$key) {
    $m = [regex]::Match($text, '"' + [regex]::Escape($key) + '"\s*:\s*"([^"]*)"')
    if ($m.Success) { return $m.Groups[1].Value } else { return $null }
}

function Set-EnvValue([string]$text, [string]$key, [string]$value) {
    $pattern = '("' + [regex]::Escape($key) + '"\s*:\s*)"[^"]*"'
    if ([regex]::IsMatch($text, $pattern)) {
        return [regex]::Replace($text, $pattern, { param($m) $m.Groups[1].Value + '"' + $value + '"' }, 1)
    }
    $envOpen = [regex]::Match($text, '"env"\s*:\s*\{')
    if (-not $envOpen.Success) { throw 'cfgGlobal.json has no "env" section.' }
    $insert = "`r`n      `"$key`": `"$value`","
    return $text.Insert($envOpen.Index + $envOpen.Length, $insert)
}

function Get-ExtraArgs([string]$text) {
    $m = [regex]::Match($text, '"extra_args"\s*:\s*"([^"]*)"')
    if ($m.Success) { return $m.Groups[1].Value } else { return '' }
}

function Set-HdrFlag([string]$text, [bool]$on) {
    $parts = @((Get-ExtraArgs $text) -split '\s+' | Where-Object { $_ -ne '' -and $_ -ne '--hdr' })
    if ($on) { $parts += '--hdr' }
    $joined = $parts -join ' '
    $pattern = '("extra_args"\s*:\s*)"[^"]*"'
    if ([regex]::IsMatch($text, $pattern)) {
        return [regex]::Replace($text, $pattern, { param($m) $m.Groups[1].Value + '"' + $joined + '"' }, 1)
    }
    $open = [regex]::Match($text, '"emu"\s*:\s*\{')
    if (-not $open.Success) { throw 'cfgGlobal.json has no "emu" section.' }
    return $text.Insert($open.Index + $open.Length, "`r`n    `"extra_args`": `"$joined`",")
}

function Read-Settings([string]$path) {
    $text = [System.IO.File]::ReadAllText($path)
    $stale = Get-EnvValue $text 'KYTY_DLSS5_MAX_STALE'
    $paper = Get-EnvValue $text 'KYTY_DLSS5_HDR_PAPER'
    $knee  = Get-EnvValue $text 'KYTY_DLSS5_HDR_KNEE'
    $peak  = Get-EnvValue $text 'KYTY_HDR_PEAK_NITS'
    $full  = Get-EnvValue $text 'KYTY_HDR_FULLFRAME_NITS'
    [pscustomobject]@{
        Hdr      = ((Get-ExtraArgs $text) -split '\s+') -contains '--hdr'
        Dlss5Hdr = ((Get-EnvValue $text 'KYTY_DLSS5_HDR') -eq '1')
        Stale    = if ($stale) { [int]$stale } else { 3 }
        Paper    = if ($paper) { [int][double]::Parse($paper, [Globalization.CultureInfo]::InvariantCulture) } else { 203 }
        Knee     = if ($knee) { [int]([double]::Parse($knee, [Globalization.CultureInfo]::InvariantCulture) * 100) } else { 80 }
        Peak     = if ($peak) { [int][double]::Parse($peak, [Globalization.CultureInfo]::InvariantCulture) } else { 1000 }
        Full     = if ($full) { [int][double]::Parse($full, [Globalization.CultureInfo]::InvariantCulture) } else { 80 }
    }
}

function Write-Settings([string]$path, $s) {
    $text = [System.IO.File]::ReadAllText($path)
    $text = Set-HdrFlag $text ([bool]$s.Hdr)
    $text = Set-EnvValue $text 'KYTY_DLSS5_HDR' ($(if ($s.Dlss5Hdr) { '1' } else { '0' }))
    $text = Set-EnvValue $text 'KYTY_DLSS5_MAX_STALE' ([string][int]$s.Stale)
    $text = Set-EnvValue $text 'KYTY_DLSS5_HDR_PAPER' ([string][int]$s.Paper)
    $text = Set-EnvValue $text 'KYTY_DLSS5_HDR_KNEE' (([double]$s.Knee / 100).ToString('0.00', [Globalization.CultureInfo]::InvariantCulture))
    $text = Set-EnvValue $text 'KYTY_HDR_PEAK_NITS' ([string][int]$s.Peak)
    $text = Set-EnvValue $text 'KYTY_HDR_FULLFRAME_NITS' ([string][int]$s.Full)
    $null = $text | ConvertFrom-Json   # still valid JSON, or nothing is written
    [System.IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($false)))
}

function Get-Builds {
    $names = @()
    $dir = Join-Path $root 'builds'
    if (Test-Path $dir) {
        $names = @(Get-ChildItem $dir -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'cfgGlobal.json') } |
                   ForEach-Object { $_.Name })
    }
    $names
}

function Get-CurrentBuild {
    $f = Join-Path $root 'faceoff.json'
    if (Test-Path $f) { try { return (Get-Content $f -Raw | ConvertFrom-Json).build } catch { } }
    $null
}

# ---- self test (no window): applies settings to a copy of a cfgGlobal.json and checks them ------------------------

if ($SelfTest) {
    $copy = Join-Path ([IO.Path]::GetTempPath()) ('cfgtest-' + [guid]::NewGuid().ToString('N') + '.json')
    Copy-Item $TestFile $copy
    $want = [pscustomobject]@{ Hdr = $true; Dlss5Hdr = $true; Stale = 45; Paper = 250; Knee = 70; Peak = 1200; Full = 150 }
    Write-Settings $copy $want
    $got = Read-Settings $copy
    $ok = ($got.Hdr -eq $true) -and ($got.Dlss5Hdr -eq $true) -and ($got.Stale -eq 45) -and ($got.Paper -eq 250) -and ($got.Knee -eq 70) -and ($got.Peak -eq 1200) -and ($got.Full -eq 150)
    $off = [pscustomobject]@{ Hdr = $false; Dlss5Hdr = $false; Stale = 3; Paper = 203; Knee = 80; Peak = 1000; Full = 80 }
    Write-Settings $copy $off
    $got2 = Read-Settings $copy
    $ok2 = ($got2.Hdr -eq $false) -and ($got2.Dlss5Hdr -eq $false) -and ($got2.Stale -eq 3)
    $extra = (Get-Content $copy -Raw | ConvertFrom-Json).emu.extra_args
    Write-Output ("round trip on: {0}, off: {1}, extra_args after off: '{2}'" -f $ok, $ok2, $extra)
    Remove-Item $copy
    if ($ok -and $ok2) { exit 0 } else { exit 1 }
}

# ---- the window ---------------------------------------------------------------------------------------------------

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$builds = Get-Builds
if ($builds.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show('No builds found next to this file.', 'HDR Settings') | Out-Null; exit 1 }
$current = Get-CurrentBuild
if (-not $current -or $builds -notcontains $current) { $current = $builds[0] }

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Faceoff HDR settings'
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.ClientSize = New-Object System.Drawing.Size(520, 600)
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9)

function Add-Label($text, $x, $y, $w, $h, $bold = $false, $gray = $false) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text; $l.Location = New-Object System.Drawing.Point($x, $y); $l.Size = New-Object System.Drawing.Size($w, $h)
    if ($bold) { $l.Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold) }
    if ($gray) { $l.ForeColor = [System.Drawing.Color]::DimGray }
    $form.Controls.Add($l); $l
}

Add-Label 'Build to change' 16 16 110 20 | Out-Null
$combo = New-Object System.Windows.Forms.ComboBox
$combo.DropDownStyle = 'DropDownList'; $combo.Location = New-Object System.Drawing.Point(130, 13); $combo.Size = New-Object System.Drawing.Size(200, 24)
$builds | ForEach-Object { [void]$combo.Items.Add($_) }
$combo.SelectedItem = $current
$form.Controls.Add($combo)
Add-Label "Faceoff starts: $current" 340 16 170 20 $false $true | Out-Null

$chkHdr = New-Object System.Windows.Forms.CheckBox
$chkHdr.Text = 'Enable HDR (needs Windows HDR on, and the game in fullscreen)'
$chkHdr.Location = New-Object System.Drawing.Point(16, 56); $chkHdr.Size = New-Object System.Drawing.Size(490, 24)
$form.Controls.Add($chkHdr)
Add-Label 'Adds --hdr. The game then sends HDR10. Windowed HDR can cost around 10 fps, so use fullscreen.' 36 82 470 34 $false $true | Out-Null

$chkDlss = New-Object System.Windows.Forms.CheckBox
$chkDlss.Text = 'Let DLSS 5 run on HDR pictures'
$chkDlss.Location = New-Object System.Drawing.Point(16, 126); $chkDlss.Size = New-Object System.Drawing.Size(490, 24)
$form.Controls.Add($chkDlss)
Add-Label 'Needs DLSS 5 switched on in Faceoff (Graphics tab). Without this, DLSS 5 is skipped while HDR is on.' 36 152 470 34 $false $true | Out-Null

function Add-Number($caption, $hint, $y, $min, $max) {
    Add-Label $caption 16 $y 230 22 $true | Out-Null
    $n = New-Object System.Windows.Forms.NumericUpDown
    $n.Location = New-Object System.Drawing.Point(250, ($y - 3)); $n.Size = New-Object System.Drawing.Size(80, 24)
    $n.Minimum = $min; $n.Maximum = $max
    $form.Controls.Add($n)
    Add-Label $hint 36 ($y + 24) 470 34 $false $true | Out-Null
    $n
}
$numStale = Add-Number 'Keep DLSS 5 running through gaps' 'Frames DLSS 5 may go without new motion data before it pauses. 3 = stock (flashes in replays), 30 = recommended. Higher can smear in cutscenes.' 204 0 600
$numPaper = Add-Number 'HDR brightness of white (nits)' 'Where white sits for DLSS 5 on HDR. 203 is standard; up to 1000 allowed. Change it only if DLSS 5 looks too bright or too dark.' 278 100 1000
$numKnee  = Add-Number 'Highlight protection (%)' 'Brightness above this share of white is compressed for DLSS 5, then restored. 80 = default.' 352 30 98

$numPeak = Add-Number 'Display peak brightness (nits)' 'What the game is told your screen can reach (default 1000). Set it to your monitor''s real peak. Not read from the monitor, and the game may ignore it.' 426 100 10000
$numFull = Add-Number 'Display full-screen brightness (nits)' 'What the game is told for a full white screen (default 80). OLED monitors are usually lower than their peak.' 500 20 10000

$status = Add-Label '' 16 554 330 36 $false $true

function Load-Build {
    $path = Join-Path $root ("builds\" + $combo.SelectedItem + "\cfgGlobal.json")
    $s = Read-Settings $path
    $chkHdr.Checked = $s.Hdr; $chkDlss.Checked = $s.Dlss5Hdr
    $numStale.Value = [Math]::Min([Math]::Max($s.Stale, 0), 600)
    $numPaper.Value = [Math]::Min([Math]::Max($s.Paper, 100), 1000)
    $numKnee.Value  = [Math]::Min([Math]::Max($s.Knee, 30), 98)
    $numPeak.Value  = [Math]::Min([Math]::Max($s.Peak, 100), 10000)
    $numFull.Value  = [Math]::Min([Math]::Max($s.Full, 20), 10000)
    $status.Text = ''
}
$combo.Add_SelectedIndexChanged({ Load-Build })

$save = New-Object System.Windows.Forms.Button
$save.Text = 'Save'; $save.Location = New-Object System.Drawing.Point(350, 556); $save.Size = New-Object System.Drawing.Size(75, 30)
$close = New-Object System.Windows.Forms.Button
$close.Text = 'Close'; $close.Location = New-Object System.Drawing.Point(435, 556); $close.Size = New-Object System.Drawing.Size(75, 30)
$close.Add_Click({ $form.Close() })
$form.Controls.Add($save); $form.Controls.Add($close)

$save.Add_Click({
    try {
        $build = [string]$combo.SelectedItem
        $path = Join-Path $root ("builds\$build\cfgGlobal.json")
        $backupDir = Join-Path $root 'backup'
        if (-not (Test-Path $backupDir)) { New-Item -ItemType Directory $backupDir | Out-Null }
        Copy-Item $path (Join-Path $backupDir ("cfgGlobal.$build." + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.json'))
        Write-Settings $path ([pscustomobject]@{
            Hdr = $chkHdr.Checked; Dlss5Hdr = $chkDlss.Checked
            Stale = [int]$numStale.Value; Paper = [int]$numPaper.Value; Knee = [int]$numKnee.Value
            Peak = [int]$numPeak.Value; Full = [int]$numFull.Value })
        $status.ForeColor = [System.Drawing.Color]::SeaGreen
        $status.Text = "Saved for '$build'. Applies the next time you start the game."
    } catch {
        $status.ForeColor = [System.Drawing.Color]::Firebrick
        $status.Text = 'Could not save: ' + $_.Exception.Message
    }
})

Load-Build
if ($env:HDR_SETTINGS_AUTOCLOSE) {
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = [int]$env:HDR_SETTINGS_AUTOCLOSE; $timer.Add_Tick({ $form.Close() }); $timer.Start()
}
[void]$form.ShowDialog()
