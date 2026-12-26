status is-interactive; or return

function __abbr_tips_mark
    # Remember whether the user expanded the first word with Space or Enter.
    if abbr -q -- (string trim -- (commandline -c | string collect))
        set -g __abbr_tips_used 1
    end
end

function __abbr_tips_cancel --on-event fish_cancel --on-event fish_posterror
    set -eg __abbr_tips_used
end

for mode in default insert
    for key in space enter ctrl-j
        bind --user --silent -M $mode $key >/dev/null; and continue
        if test $key = space
            bind -M $mode $key __abbr_tips_mark expand-abbr self-insert
        else
            bind -M $mode $key __abbr_tips_mark execute
        end
    end
end

function __abbr_tips_install --on-event abbr_tips_install --on-event abbr_tips_update
    # Older versions exported both lists to every process.
    set -eU __ABBR_TIPS_KEYS
    set -eU __ABBR_TIPS_VALUES
    __abbr_tips_init
end

function __abbr_tips --on-event fish_postexec -d 'Suggest a shortcut for the last command'
    if set -q __abbr_tips_used
        set -eg __abbr_tips_used
        return
    end

    set -l cmd (string trim -- "$argv[1]" | string collect)
    test -n "$cmd"; or return
    # Keep spaces inside quotes and escaped tokens intact.
    if string match -qr '  |\t' -- "$cmd"; and not string match -qr '["\x27\x5c]' -- "$cmd"
        set cmd (string replace -ra '[ \t]+' ' ' -- "$cmd" | string collect)
    end
    set -l words (string split -m1 ' ' -- "$cmd")

    # Use the actual resulting definitions, even after a failed edit or a rename.
    switch $words[1]
        case abbr alias functions source
            __abbr_tips_init
            return
    end

    # conf.d loads before the user's config.fish. Wait for the first command.
    set -qg __ABBR_TIPS_KEYS; or __abbr_tips_init
    set -l index (__abbr_tips_find "$cmd"); or return
    # Only look up a command after finding a candidate. Assignments are legal
    # at the start of an expansion (e.g. LANG=C git branch).
    if not string match -qr '^[A-Za-z_]\w*=' -- "$words[1]"
        type -q -- "$words[1]"; or return
    end

    set -l name $__ABBR_TIPS_KEYS[$index]
    set -l expansion $__ABBR_TIPS_VALUES[$index]
    test "$name" != "$words[1]"; or return
    if test $index -gt $__abbr_tips_abbr_count
        # An alias may wrap another alias, e.g. llg for "ll | grep".
        functions -q -- "$name"; or return
    else if functions -q -- "$words[1]"
        contains -- "$words[1]" $ABBR_TIPS_ALIAS_WHITELIST; or return
    end

    # Interpret escapes only in the template, never in the user's command.
    set -l prompt "\n💡 \e[1m{{ .abbr }}\e[0m => {{ .cmd }}"
    set -q ABBR_TIPS_PROMPT; and set prompt "$ABBR_TIPS_PROMPT"
    set prompt (printf '%b' "$prompt" | string collect -N)
    string replace -a -- '{{ .abbr }}' "$name" "$prompt" | string replace -a -- '{{ .cmd }}' "$expansion"
end

function __abbr_tips_uninstall --on-event abbr_tips_uninstall
    __abbr_tips_clean
end
