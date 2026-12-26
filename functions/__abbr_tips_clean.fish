function __abbr_tips_clean -d 'Remove only bindings and state owned by this plugin'
    for mode in default insert
        for key in space enter ctrl-j
            if bind --user -s -M $mode $key | string match -qr ' __abbr_tips_mark (expand-abbr self-insert|execute)$'
                bind --erase --user -M $mode $key
            end
        end
    end
    set -eg __abbr_tips_used
    set -eg __abbr_tips_abbr_count
    set -eg __ABBR_TIPS_KEYS
    set -eg __ABBR_TIPS_VALUES
    functions -e __abbr_tips __abbr_tips_mark __abbr_tips_cancel __abbr_tips_find \
        __abbr_tips_init __abbr_tips_install __abbr_tips_uninstall __abbr_tips_clean
end
