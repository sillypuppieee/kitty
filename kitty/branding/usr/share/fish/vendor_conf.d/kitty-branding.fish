# Enable with: set -U KITTY_PROMPT 1
# Disable with: set -eU KITTY_PROMPT (takes effect in a new shell)
status is-interactive; or return
set -q KITTY_PROMPT; and test "$KITTY_PROMPT" = 1; or return

function kitty_banner --on-event fish_postexec
    set_color E8A6CA
    if set -q KITTY_WINDOW_ID; or test "$TERM" = xterm-kitty
        printf '\e]66;s=2;ᯠ ⑅ ᯄ\a\n\n'
    else
        printf 'ᯠ ⑅ ᯄ\n\n'
    end
    set_color normal
end

function fish_prompt
    set_color E8A6CA
    printf '╰─ %s' "$USER"
    set_color 8F8492
    printf ' │ '
    set_color DED5DF
    printf '%s ' (prompt_pwd)
    set_color E8A6CA
    printf '❯ '
    set_color normal
end

kitty_banner
