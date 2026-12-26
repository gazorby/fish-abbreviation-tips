function __abbr_tips_find --argument-names cmd
    contains -i -- "$cmd" $__ABBR_TIPS_VALUES; and return 0

    if set -q ABBR_TIPS_REGEXES
        for pattern in $ABBR_TIPS_REGEXES
            set -l match (string match -r -- "$pattern" "$cmd")
            set -q match[2]; or continue
            contains -i -- "$match[2]" $__ABBR_TIPS_VALUES; and return 0
        end
        return 1
    end

    # Test complete words, longest first. Bound the work for pasted file lists.
    set -l parts (string split -m16 ' ' -- "$cmd")
    while set -q parts[2]
        set -e parts[-1]
        contains -i -- "$parts" $__ABBR_TIPS_VALUES; and return 0
    end
    return 1
end
