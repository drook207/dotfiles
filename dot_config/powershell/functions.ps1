# PowerShell ports of dot_config/zsh/functions.zsh, plus the Windows compiler
# environments. Keep this file ASCII (see profile.ps1).

# Start yazi and cd into the directory it was left in (yazi's shell wrapper)
function y {
    $tmp = (New-TemporaryFile).FullName
    try {
        yazi @args --cwd-file="$tmp"
        $cwd = Get-Content -LiteralPath $tmp -Encoding UTF8 -TotalCount 1
        if ($cwd -and $cwd -ne $PWD.Path -and (Test-Path -LiteralPath $cwd -PathType Container)) {
            Set-Location -LiteralPath $cwd
        }
    } finally {
        Remove-Item -LiteralPath $tmp
    }
}

# Unpack an archive into a folder named after it (Windows' tar also reads zip)
function extract {
    param([Parameter(Mandatory)][string]$Archive)
    $file = Get-Item -LiteralPath $Archive -ErrorAction Stop
    $dir = Join-Path $PWD.Path ($file.Name -replace '(\.tar)?\.[^.]+$', '')
    if (Test-Path -LiteralPath $dir) { throw "$dir already exists." }
    New-Item -ItemType Directory -Path $dir | Out-Null
    tar -xf $file.FullName -C $dir
}

# --- herdr layouts -----------------------------------------------------------
# Fail with a message unless running inside a herdr pane
function Assert-Herdr([string]$Name) {
    if (-not $env:HERDR_PANE_ID) { throw "You must start herdr to use $Name." }
}

# Split a herdr pane without focusing it and return the new pane's id
function Split-HerdrPane([string]$Pane, [string]$Direction, [double]$Ratio, [string]$Cwd) {
    # Invariant culture: 0.85, not 0,85
    $r = $Ratio.ToString('0.####', [cultureinfo]::InvariantCulture)
    $json = herdr pane split $Pane --direction $Direction --ratio $r --cwd $Cwd --no-focus | Out-String
    ($json | ConvertFrom-Json).result.pane.pane_id
}

# Herdr Dev Layout: editor (left), AI (right), terminal (bottom 15 %).
# Usage: hdl <ai> [<second_ai>]     e.g. hdl claude
function hdl {
    param([Parameter(Mandatory)][string]$Ai, [string]$SecondAi)
    Assert-Herdr hdl
    $dir = $PWD.Path
    $editorPane = $env:HERDR_PANE_ID
    herdr tab rename $env:HERDR_TAB_ID (Split-Path $dir -Leaf) | Out-Null

    Split-HerdrPane $editorPane down 0.85 $dir | Out-Null
    $aiPane = Split-HerdrPane $editorPane right 0.7 $dir
    if ($SecondAi) {
        $ai2Pane = Split-HerdrPane $aiPane down 0.5 $dir
        herdr pane run $ai2Pane $SecondAi | Out-Null
    }
    herdr pane run $aiPane $Ai | Out-Null
    herdr pane run $editorPane "$env:EDITOR ." | Out-Null
}

# Run hdl in one tab per subdirectory of the current directory.
# Usage: hdlm <ai> [<second_ai>]
function hdlm {
    param([Parameter(Mandatory)][string]$Ai, [string]$SecondAi)
    Assert-Herdr hdlm
    $quote = { "'" + ($args[0] -replace "'", "''") + "'" }
    $command = "hdl $(& $quote $Ai)"
    if ($SecondAi) { $command += " $(& $quote $SecondAi)" }
    herdr workspace rename $env:HERDR_WORKSPACE_ID (Split-Path $PWD.Path -Leaf) | Out-Null

    $first = $true
    foreach ($dir in Get-ChildItem -Directory) {
        if ($first) {
            herdr pane run $env:HERDR_PANE_ID "cd $(& $quote $dir.FullName); $command" | Out-Null
            $first = $false
        } else {
            $json = herdr tab create --workspace $env:HERDR_WORKSPACE_ID --cwd $dir.FullName --no-focus | Out-String
            herdr pane run ($json | ConvertFrom-Json).result.root_pane.pane_id $command | Out-Null
        }
    }
}

# Herdr Dev Square: editor | lazygit / terminal | AI, in four equal panes.
# Usage: hds [<ai>]     (default: claude)
function hds {
    param([string]$Ai = 'claude')
    Assert-Herdr hds
    $dir = $PWD.Path
    $editorPane = $env:HERDR_PANE_ID
    herdr tab rename $env:HERDR_TAB_ID (Split-Path $dir -Leaf) | Out-Null

    $terminalPane = Split-HerdrPane $editorPane down 0.5 $dir
    $gitPane = Split-HerdrPane $editorPane right 0.5 $dir
    $aiPane = Split-HerdrPane $terminalPane right 0.5 $dir

    herdr pane run $editorPane "$env:EDITOR ." | Out-Null
    herdr pane run $gitPane lazygit | Out-Null
    herdr pane run $aiPane $Ai | Out-Null
}

# Herdr Swarm Layout: tile <count> panes in a grid, same command in each.
# Usage: hsl <pane_count> <command>     e.g. hsl 4 claude
function hsl {
    param(
        [Parameter(Mandatory)][ValidateRange(1, 64)][int]$Count,
        [Parameter(Mandatory, ValueFromRemainingArguments)][string[]]$Command
    )
    Assert-Herdr hsl
    $dir = $PWD.Path
    herdr tab rename $env:HERDR_TAB_ID (Split-Path $dir -Leaf) | Out-Null
    $cols = [int][math]::Ceiling([math]::Sqrt($Count))

    # Split the rightmost column off at 1/(n-k+1) so columns are even, left to right
    $columns = @($env:HERDR_PANE_ID)
    for ($k = 1; $k -lt $cols; $k++) {
        $columns += Split-HerdrPane $columns[-1] right (1 / ($cols - $k + 1)) $dir
    }

    # Split each column into its share of rows, evenly, top to bottom
    $panes = @()
    for ($i = 0; $i -lt $cols; $i++) {
        $rows = [int][math]::Floor($Count / $cols)
        if ($i -lt $Count % $cols) { $rows++ }
        $last = $columns[$i]
        $panes += $last
        for ($j = 1; $j -lt $rows; $j++) {
            $last = Split-HerdrPane $last down (1 / ($rows - $j + 1)) $dir
            $panes += $last
        }
    }
    foreach ($pane in $panes) { herdr pane run $pane ($Command -join ' ') | Out-Null }
}

# --- Compiler environments ---------------------------------------------------
# Load the Visual Studio x64 environment (cl, link, Windows SDK) into this shell
function Enter-VsDevEnv {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (-not (Test-Path $vswhere)) { throw "vswhere.exe nicht gefunden." }

    $installPath = & $vswhere -latest -products * -property installationPath
    if (-not $installPath) { throw "Keine Visual Studio Installation gefunden." }

    $vsDevCmd = Join-Path $installPath "Common7\Tools\VsDevCmd.bat"
    if (-not (Test-Path $vsDevCmd)) { throw "VsDevCmd.bat nicht gefunden: $vsDevCmd" }

    cmd.exe /c "`"$vsDevCmd`" -arch=x64 -host_arch=x64 && set" |
        ForEach-Object {
            if ($_ -match "^(.*?)=(.*)$") {
                [System.Environment]::SetEnvironmentVariable($matches[1], $matches[2], "Process")
            }
        }

    Write-Host "Visual Studio x64 Environment geladen."
    Write-Host "Compiler:"
    cl 2>&1 | Select-Object -First 3
}

# Put a MinGW toolchain (default: the one from the Qt installer) first on PATH
function Enter-MingwEnv {
    param([string]$MingwRoot = "D:\Qt\Tools\mingw1310_64")

    if (-not (Test-Path $MingwRoot)) { throw "MinGW Installation nicht gefunden: $MingwRoot" }
    $binPath = Join-Path $MingwRoot "bin"
    if (-not (Test-Path $binPath)) { throw "MinGW bin-Verzeichnis nicht gefunden: $binPath" }

    $env:PATH = "$binPath;$env:PATH"
    $env:MINGW_ROOT = $MingwRoot
    $env:CC = "gcc"
    $env:CXX = "g++"

    Write-Host "MinGW Environment geladen."
    Write-Host "Root: $MingwRoot"
    Write-Host ""
    Write-Host "gcc:"
    gcc --version | Select-Object -First 1
    Write-Host "g++:"
    g++ --version | Select-Object -First 1
    Write-Host "mingw32-make:"
    mingw32-make --version | Select-Object -First 1
}
