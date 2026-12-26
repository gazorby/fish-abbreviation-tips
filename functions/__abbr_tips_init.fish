function __abbr_tips_init -d "Index literal abbreviations and aliases for this shell"
    set -l keys
    set -l values

    # Only literal expansions usable at the start of a command have a reverse lookup.
    # Fish names cannot contain spaces. Split once, then decode each column in bulk
    # so quotes, escaped newlines and a second "--" in the expansion survive.
    set -l pairs (abbr --show | string replace -rf '^abbr -a (?:--position anywhere )?-- ' '')
    if set -q pairs[1]
        string split -m1 -f1 ' ' -- $pairs | string join ' ' | read --tokenize --array keys
        string split -m1 -f2 ' ' -- $pairs | string join ' ' | read --tokenize --array values
    end

    set -gu __abbr_tips_abbr_count (count $keys)
    # Fish's alias listing can omit bodies containing quotes. Read the original
    # "alias name body" or "alias name=body" description from each function header.
    # Avoid autoloading Fish's built-in prompts and completion helpers.
    set -l names (functions --all --names | string match -rv '^(?:__)?fish_')
    functions -- $names | string match 'function * --description *alias*' | while read --tokenize --array header
        test "$header[-2]" = --description; or continue
        string match -rq '(?s)^alias (?<alias_name>[^= ]+)[= ](?<body>.+)$' -- "$header[-1]"; or continue
        test "$alias_name" = "$header[2]"; or continue
        # A trailing space is common in aliases copied from other shells.
        set body (string trim -- "$body" | string collect)
        test -n "$body"; or continue
        set -a keys "$alias_name"
        set -a values "$body"
    end

    set -gu __ABBR_TIPS_KEYS $keys
    set -gu __ABBR_TIPS_VALUES $values
end
