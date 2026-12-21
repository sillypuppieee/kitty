# Kitty — Official Terminal Identity

## Signature

`ᯠ ⑅ ᯄ`

Kitty uses a distinctive two-line terminal prompt, combining an enlarged Unicode signature with a minimal, functional command line.

## Official layout

```text
ᯠ ⑅ ᯄ

╰─ username │ ~/directory ❯
```

## Colour palette

| Element | Colour |
|---|---|
| Signature | #E8A6CA |
| Username | #E8A6CA |
| Branch indicator | #E8A6CA |
| Separator | #8F8492 |
| Working directory | #DED5DF |
| Command indicator | #E8A6CA |
| Command input | Terminal default |

## Reference Fish implementation

```fish
function kitty_banner --on-event fish_postexec
    set_color E8A6CA
    printf "\e]66;s=2;ᯠ ⑅ ᯄ\a\n\n"
    set_color normal
end

function fish_prompt
    set_color E8A6CA
    printf "╰─ %s" $USER
    set_color 8F8492
    printf " │ "
    set_color DED5DF
    printf "%s " (prompt_pwd)
    set_color E8A6CA
    printf "❯ "
    set_color normal
end

kitty_banner
```

## Implementation requirements

- Render the signature at 200% of the normal terminal font size using the Kitty terminal's OSC 66 text-sizing protocol.
- Keep all other text at its normal size.
- Render the enlarged signature independently of the interactive Fish prompt to prevent cursor positioning and command-line redraw issues.
- Provide a standard-size fallback for unsupported terminal emulators.
- Display the current username and working directory dynamically.
- Preserve normal command completion, history and syntax highlighting.
- Avoid external dependencies and unnecessary subprocesses.
- Allow users to customise or disable the prompt.
- Preserve existing custom shell configurations during migration unless the user explicitly opts into Kitty branding.

## Distribution integration

Include the official prompt in fresh Kitty installations using Fish.

Keep its implementation separate from KAT and other critical system components. Terminal branding must remain optional and must never interfere with system recovery or shell functionality.

Validate rendering, command editing, terminal resizing and fallback behaviour before release.

This specification supersedes the original single-line terminal signature.