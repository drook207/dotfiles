# Inside herdr: name the tab after the current folder (like tmux automatic-rename).
# herdr has no built-in option for this, so rename the tab on every cd.
if set -q HERDR_TAB_ID; and status is-interactive; and command -q herdr
    function _herdr_tab_name --on-variable PWD
        set -l name (path basename -- $PWD)
        test "$PWD" = "$HOME"; and set name '~'
        test -z "$name"; and set name /
        test "$name" = "$_herdr_tab_last"; and return
        set -g _herdr_tab_last $name
        herdr tab rename $HERDR_TAB_ID $name >/dev/null 2>&1 &
        disown 2>/dev/null
    end
    _herdr_tab_name
end
