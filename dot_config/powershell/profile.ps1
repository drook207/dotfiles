# PowerShell profile for Windows, the counterpart of dot_zshrc (starship,
# zoxide, mise, fzf, abbreviations, Kanagawa Paper Ink colors).
# Loaded from $PROFILE (see "Windows" in the README):
#   . "$HOME\.config\powershell\profile.ps1"
# Made for PowerShell 7; missing tools and modules are skipped.
# Keep this file ASCII: Windows PowerShell 5.1 misreads UTF-8 without a BOM.

function Test-Tool([string]$Name) {
    [bool](Get-Command $Name -CommandType Application -ErrorAction Ignore)
}

# --- WSL panes in herdr ------------------------------------------------------
# herdr has one shell for all panes. Its WSL keys (prefix+alt+c/h/v) set this
# variable, and the pane becomes a WSL shell before anything else is loaded.
if ($env:HERDR_PANE_SHELL -eq 'wsl' -and (Test-Tool wsl.exe)) {
    $env:HERDR_PANE_SHELL = $null
    $started = Get-Date
    # The default distro and its login shell, in the same folder (D:\x is
    # /mnt/d/x there); from the Windows home, start in the Linux home
    if ($PWD.Path.TrimEnd('\', '.') -eq $HOME) { wsl.exe --cd '~' } else { wsl.exe }
    # Close the pane with WSL, but stay in PowerShell if WSL failed to start
    if (((Get-Date) - $started).TotalSeconds -gt 2) { exit }
}

# --- Environment -------------------------------------------------------------
$env:EDITOR = 'nvim'
$env:VISUAL = 'nvim'
$env:PATH = (@("$HOME\.local\bin") + ($env:PATH -split ';') | Where-Object { $_ } | Select-Object -Unique) -join ';'

# fzf: Kanagawa Paper Ink (same as zsh)
$env:FZF_DEFAULT_OPTS = '--color=bg:-1,bg+:#2A2A37,fg:-1,fg+:#DCD7BA,hl:#938AA9,hl+:#c4746e --color=header:#b6927b,info:#658594,pointer:#7AA89F --color=marker:#7AA89F,prompt:#c4746e,spinner:#8ea49e'
if (Test-Tool fd) {
    $env:FZF_DEFAULT_COMMAND = 'fd --type f --hidden --follow --exclude .git'
    $env:FZF_CTRL_T_COMMAND = $env:FZF_DEFAULT_COMMAND
    $env:FZF_ALT_C_COMMAND = 'fd --type d --hidden --follow --exclude .git'
}

# yazi needs file.exe, which comes with Git for Windows (<git>\usr\bin)
if (-not $env:YAZI_FILE_ONE) {
    $git = Get-Command git -CommandType Application -ErrorAction Ignore | Select-Object -First 1
    if ($git) {
        $file = Join-Path (Split-Path (Split-Path $git.Source)) 'usr\bin\file.exe'
        if (Test-Path -LiteralPath $file) { $env:YAZI_FILE_ONE = $file }
    }
}

. "$PSScriptRoot\functions.ps1"

# Scripts and `pwsh -Command ...` don't need anything below
if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) { return }

# --- PSReadLine: history, suggestions, colors --------------------------------
Import-Module PSReadLine
$psrl = (Get-Module PSReadLine).Version

# EditMode resets all key bindings, so it comes first
Set-PSReadLineOption -EditMode Emacs
Set-PSReadLineOption -BellStyle None -MaximumHistoryCount 100000 -HistoryNoDuplicates -HistorySearchCursorMovesToEnd

# Like HIST_IGNORE_SPACE: a leading space keeps a line out of the history.
# Everything else goes to PSReadLine's own handler, which keeps lines that look
# like they contain passwords or tokens out of the history file.
if (-not $global:DefaultHistoryHandler) {
    $global:DefaultHistoryHandler = (Get-PSReadLineOption).AddToHistoryHandler
}
Set-PSReadLineOption -AddToHistoryHandler {
    param([string]$line)
    if ($line -match '^\s') { return $false }
    if ($global:DefaultHistoryHandler) { return $global:DefaultHistoryHandler.Invoke($line) }
    return $true
}

$esc = [char]27
Set-PSReadLineOption -Colors @{
    Default   = '#DCD7BA'
    Command   = '#8ea49e'
    Keyword   = '#a292a3'
    String    = '#c4b28a'
    Number    = '#c4b28a'
    Parameter = '#938AA9'
    Operator  = '#b6927b'
    Variable  = '#a292a3'
    Type      = '#a292a3'
    Member    = '#8ea49e'
    Comment   = '#727169'
    Error     = '#c4746e'
    Emphasis  = '#c4746e'
    Selection = "$esc[48;2;54;54;70m"
}
if ($psrl -ge [version]'2.1.0') {
    # Fish-like suggestions from the history
    Set-PSReadLineOption -PredictionSource History
    Set-PSReadLineOption -Colors @{ InlinePrediction = '#727169' }
}
if ($psrl -ge [version]'2.2.0') { Set-PSReadLineOption -PredictionViewStyle InlineView }

# --- Keybindings -------------------------------------------------------------
Set-PSReadLineKeyHandler -Chord 'UpArrow', 'Ctrl+p' -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Chord 'DownArrow', 'Ctrl+n' -Function HistorySearchForward
Set-PSReadLineKeyHandler -Chord 'Ctrl+RightArrow' -Function ForwardWord
Set-PSReadLineKeyHandler -Chord 'Ctrl+LeftArrow' -Function BackwardWord
Set-PSReadLineKeyHandler -Chord Home -Function BeginningOfLine
Set-PSReadLineKeyHandler -Chord End -Function EndOfLine
Set-PSReadLineKeyHandler -Chord Delete -Function DeleteChar
Set-PSReadLineKeyHandler -Chord 'Ctrl+Delete' -Function KillWord
Set-PSReadLineKeyHandler -Chord 'Ctrl+Backspace' -Function BackwardKillWord
Set-PSReadLineKeyHandler -Chord Tab -Function MenuComplete       # PSFzf takes over below
if ($psrl -ge [version]'2.1.0') {
    Set-PSReadLineKeyHandler -Chord 'Ctrl+f' -Function AcceptSuggestion
}
Set-PSReadLineKeyHandler -Chord 'Ctrl+x,Ctrl+e' -Function ViEditVisually   # edit line in $EDITOR

# Esc Esc: toggle sudo in front of the line (Windows' own sudo or gsudo)
$global:SudoCommand = @('sudo', 'gsudo') | Where-Object { Test-Tool $_ } | Select-Object -First 1
if ($global:SudoCommand) {
    Set-PSReadLineKeyHandler -Chord 'Escape,Escape' -BriefDescription ToggleSudo -ScriptBlock {
        $line = $null; $cursor = $null
        [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
        $prefix = "$global:SudoCommand "
        if ($line.StartsWith($prefix)) {
            [Microsoft.PowerShell.PSConsoleReadLine]::Delete(0, $prefix.Length)
        } else {
            [Microsoft.PowerShell.PSConsoleReadLine]::SetCursorPosition(0)
            [Microsoft.PowerShell.PSConsoleReadLine]::Insert($prefix)
        }
        [Microsoft.PowerShell.PSConsoleReadLine]::EndOfLine()
    }
}

# --- Abbreviations (expand on space/enter, like zsh-abbr) --------------------
$global:Abbreviations = @{}
function Add-Abbreviation([string]$Name, [string]$Expansion) {
    # Skipped if the program is missing, so e.g. `ls` stays Get-ChildItem
    if (Test-Tool ($Expansion -split ' ')[0]) { $global:Abbreviations[$Name] = $Expansion }
}
Add-Abbreviation pi 'winget install'
Add-Abbreviation pss 'winget search'
Add-Abbreviation pr 'winget uninstall'
Add-Abbreviation pu 'winget upgrade --all'
Add-Abbreviation lg 'lazygit'
Add-Abbreviation n 'nvim'
Add-Abbreviation gst 'git status'
Add-Abbreviation grep 'rg'
Add-Abbreviation ls 'eza'
Add-Abbreviation ll 'eza -al'
Add-Abbreviation find 'fd'

# Expand the first word of the line if the cursor is right behind it
function Expand-Abbreviation {
    $line = $null; $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
    if ($cursor -lt $line.Length -and $line[$cursor] -notmatch '\s') { return }
    if ($line.Substring(0, $cursor) -match '^(\s*)(\S+)$' -and $global:Abbreviations.ContainsKey($Matches[2])) {
        [Microsoft.PowerShell.PSConsoleReadLine]::Replace(
            $Matches[1].Length, $Matches[2].Length, $global:Abbreviations[$Matches[2]])
    }
}

Set-PSReadLineKeyHandler -Chord Spacebar -BriefDescription ExpandAbbreviation -ScriptBlock {
    Expand-Abbreviation
    [Microsoft.PowerShell.PSConsoleReadLine]::Insert(' ')
}

# Enter also does zsh's AUTO_CD: a line that is just a directory becomes `cd`
Set-PSReadLineKeyHandler -Chord Enter -BriefDescription ExpandAndAccept -ScriptBlock {
    Expand-Abbreviation
    $line = $null; $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
    if ($line -match '^\s*([^\s''"|;&$(){}<>@#`]+)\s*$') {
        $dir = $Matches[1]
        if ((Test-Path -LiteralPath $dir -PathType Container -ErrorAction Ignore) -and
            -not (Get-Command $dir -ErrorAction Ignore)) {
            [Microsoft.PowerShell.PSConsoleReadLine]::Replace(0, $line.Length, "cd '$dir'")
        }
    }
    [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
}

# --- Autopair (like zsh-autopair) --------------------------------------------
$global:AutoPairs = @{ '(' = ')'; '[' = ']'; '{' = '}'; '"' = '"'; "'" = "'" }

Set-PSReadLineKeyHandler -Chord '(', '[', '{', '"', "'" -BriefDescription InsertPair -ScriptBlock {
    param($key, $arg)
    $open = [string]$key.KeyChar
    $close = $global:AutoPairs[$open]
    $line = $null; $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
    $before = if ($cursor -gt 0) { [string]$line[$cursor - 1] } else { '' }
    $after = if ($cursor -lt $line.Length) { [string]$line[$cursor] } else { '' }

    if ($open -eq $close -and $after -eq $close) {
        [Microsoft.PowerShell.PSConsoleReadLine]::SetCursorPosition($cursor + 1)
    } elseif ($after -match '[^\s)\]}]' -or ($open -eq $close -and $before -match '[\w"'']')) {
        [Microsoft.PowerShell.PSConsoleReadLine]::Insert($open)
    } else {
        [Microsoft.PowerShell.PSConsoleReadLine]::Insert("$open$close")
        [Microsoft.PowerShell.PSConsoleReadLine]::SetCursorPosition($cursor + 1)
    }
}

Set-PSReadLineKeyHandler -Chord ')', ']', '}' -BriefDescription SkipPair -ScriptBlock {
    param($key, $arg)
    $line = $null; $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
    if ($cursor -lt $line.Length -and $line[$cursor] -eq $key.KeyChar) {
        [Microsoft.PowerShell.PSConsoleReadLine]::SetCursorPosition($cursor + 1)
    } else {
        [Microsoft.PowerShell.PSConsoleReadLine]::Insert([string]$key.KeyChar)
    }
}

Set-PSReadLineKeyHandler -Chord Backspace -BriefDescription DeletePair -ScriptBlock {
    param($key, $arg)
    $line = $null; $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
    if ($cursor -gt 0 -and $cursor -lt $line.Length -and
        $global:AutoPairs[[string]$line[$cursor - 1]] -eq [string]$line[$cursor]) {
        [Microsoft.PowerShell.PSConsoleReadLine]::Delete($cursor - 1, 2)
    } else {
        [Microsoft.PowerShell.PSConsoleReadLine]::BackwardDeleteChar($key, $arg)
    }
}

# --- Modules -----------------------------------------------------------------
# Install-PSResource PSFzf, posh-git, Terminal-Icons
foreach ($module in 'posh-git', 'Terminal-Icons') {      # git completion; icons for Get-ChildItem
    Import-Module $module -ErrorAction Ignore
}
if ((Test-Tool fzf) -and (Get-Module PSFzf -ListAvailable)) {
    Import-Module PSFzf
    # Ctrl-T, Ctrl-R (Alt-C is bound by default) and fzf for every Tab completion
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
    Set-PSReadLineKeyHandler -Chord Tab -ScriptBlock { Invoke-FzfTabCompletion }
}

# --- Tools -------------------------------------------------------------------
# mise first: it may provide the other tools
if (Test-Tool mise) { mise activate pwsh | Out-String | Invoke-Expression }
if (Test-Tool chezmoi) { chezmoi completion powershell | Out-String | Invoke-Expression }
if (Test-Tool starship) { Invoke-Expression (& starship init powershell) }

# Inside herdr: name the tab after the current folder on every cd
if ($env:HERDR_TAB_ID -and $PSVersionTable.PSVersion.Major -ge 7 -and (Test-Tool herdr)) {
    function Set-HerdrTabName {
        $name = if ($PWD.Path -eq $HOME) { '~' } else { Split-Path $PWD.Path -Leaf }
        if ($name -eq $global:HerdrTabLast) { return }
        $global:HerdrTabLast = $name
        herdr tab rename $env:HERDR_TAB_ID $name *> $null
    }
    $ExecutionContext.SessionState.InvokeCommand.LocationChangedAction = { Set-HerdrTabName }
    Set-HerdrTabName
}

# Local overrides that should not live in this file (not tracked)
if (Test-Path -LiteralPath "$PSScriptRoot\local.ps1") { . "$PSScriptRoot\local.ps1" }

# zoxide as `cd` - must stay last (hooks into the prompt set up by starship)
if (Test-Tool zoxide) { zoxide init powershell --cmd cd | Out-String | Invoke-Expression }
