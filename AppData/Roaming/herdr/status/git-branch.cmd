@echo off
rem herdr status: branch (or short commit) of the focused pane's Git repo; prints
rem nothing outside a repo, which hides the entry.
set "branch="
for /f "delims=" %%b in ('git -C "%HERDR_ACTIVE_PANE_CWD%\." branch --show-current 2^>nul') do set "branch=%%b"
if not defined branch for /f "delims=" %%b in ('git -C "%HERDR_ACTIVE_PANE_CWD%\." rev-parse --short HEAD 2^>nul') do set "branch=%%b"
if defined branch echo %branch%
exit /b 0
