# Run with fish --no-config tests/run.fish. The interactive child needs a
# disposable home because --no-config turns universal variables into globals.
if not set -q __tips_test_root; or test "$argv[1]" != --isolated
    set -l root (path resolve (status dirname)/..)
    set -l tmp (mktemp -d)
    or exit 1
    command env -i HOME="$tmp" TERM=dumb PATH=/usr/bin:/bin \
        XDG_CONFIG_DIRS="$tmp/etc" XDG_DATA_DIRS="$tmp/share" \
        __tips_test_root="$root" (status fish-path) --private --interactive "$root/tests/run.fish" --isolated
    set -l result $status
    command rm -rf -- "$tmp"
    exit $result
end

cd "$HOME"
or exit 1
set -p fish_function_path "$__tips_test_root/functions"

function fail
    printf 'FAIL %s\n' "$argv" >&2
    status stack-trace >&2
    exit 1
end

# Fish sends event output to the terminal even inside a command substitution.
# Capture the handler directly for output checks and use emit for state changes.
function tip --argument-names input expected
    set -l actual (__abbr_tips "$input" 2>&1 | string collect)
    if test "$actual" != "$expected"
        fail (string escape -- "$input") expected (string escape -- "$expected") got (string escape -- "$actual")
    end
end

function check_cache
    for name in __ABBR_TIPS_KEYS __ABBR_TIPS_VALUES
        set -qg $name
        or fail "missing global $name"
        set -qx $name
        and fail "exported $name"
        set -qU $name
        and fail "universal $name"
    end
    test (count $__ABBR_TIPS_KEYS) -eq (count $__ABBR_TIPS_VALUES)
    or fail 'misaligned keys and values'
end

abbr -a -- short 'echo show'
abbr -a -- a__prefix 'echo prefix'
abbr -a -- duplicate 'echo show'
abbr -a -- long 'echo show --'
abbr -a -- quoted 'printf "%s\n" "two words"'
abbr -a -- escaped 'echo two\ words'
abbr -a -- literal 'echo (touch marker) $HOME'
abbr -a -- missing '__tips_missing show'
abbr -a --position anywhere any 'echo anywhere'
abbr -a --set-cursor cursor 'echo %'
abbr -a --regex 'r[0-9]+' pattern 'echo dynamic'
abbr -a --command echo arg 'echo argument'
abbr -a --function echo dynamic
abbr -a -- locale 'LANG=C echo hello'
abbr -a -- true true
alias tips_alias='echo log --format=a=b'
alias tips_padded='echo padded '
alias tips_quoted='printf "%s\n" "alias words"'
abbr -a -- wrapped 'tips_alias show'

bind --user -M default space self-insert
set -l original_space (bind --user -s -M default space)

source "$__tips_test_root/conf.d/abbr_tips.fish"
functions -q __abbr_tips
or fail 'could not load plugin'
set -g ABBR_TIPS_PROMPT '{{ .abbr }} => {{ .cmd }}'
emit fish_postexec 'echo unrelated'
check_cache
contains -- tips_alias $__ABBR_TIPS_KEYS
or fail 'alias missing after first command'

tip 'echo show' 'short => echo show'
tip 'echo prefix' 'a__prefix => echo prefix'
tip 'echo   show' 'short => echo show'
tip 'echo show --' 'long => echo show --'
tip 'echo show -- file' 'long => echo show --'
tip 'echo anywhere' 'any => echo anywhere'
tip 'LANG=C echo hello' 'locale => LANG=C echo hello'
tip 'echo %'
tip 'echo dynamic'
tip 'echo argument'
tip 'echo showroom'
set -g __abbr_tips_used 1
tip 'echo show'
tip 'echo show' 'short => echo show'
set -g __abbr_tips_used 1
emit fish_cancel
tip 'echo show' 'short => echo show'
tip 'printf "%s\n" "two words"' 'quoted => printf "%s\n" "two words"'
tip 'echo two\ words' 'escaped => echo two\ words'
tip 'echo (touch marker) $HOME' 'literal => echo (touch marker) $HOME'
test -e marker
and fail 'executed a command substitution'
tip '__tips_missing show'
tip true
tip 'echo log --format=a=b' 'tips_alias => echo log --format=a=b'
tip 'echo padded argument' 'tips_padded => echo padded'
tip 'functions -D fish_title'
tip 'functions --details fish_title'
tip 'cd -'
tip 'printf "%s\n" "alias words"' 'tips_quoted => printf "%s\n" "alias words"'
tip 'tips_alias show'
alias tips_pipe 'tips_alias | cat'
emit fish_postexec 'alias tips_pipe "tips_alias | cat"'
tip 'tips_alias | cat' 'tips_pipe => tips_alias | cat'
set -g ABBR_TIPS_ALIAS_WHITELIST tips_alias
tip 'tips_alias show' 'wrapped => tips_alias show'

emit abbr_tips_install
check_cache
abbr -a fresh "echo add -- file"
emit fish_postexec 'abbr -a fresh "echo add -- file"'
tip 'echo add -- file' 'fresh => echo add -- file'
abbr -a fresh 'echo changed'
emit fish_postexec "abbr -a fresh 'echo changed'"
tip 'echo add -- file'
tip 'echo changed' 'fresh => echo changed'
abbr -e fresh
emit fish_postexec 'abbr -e fresh'
tip 'echo changed'

alias tips_new "echo new"
emit fish_postexec 'alias tips_new "echo new"'
tip 'echo new' 'tips_new => echo new'
alias tips_new="echo new --choice=a=b"
emit fish_postexec 'alias tips_new="echo new --choice=a=b"'
tip 'echo new'
tip 'echo new --choice=a=b' 'tips_new => echo new --choice=a=b'
functions --erase tips_new
emit fish_postexec 'functions --erase tips_new'
tip 'echo new --choice=a=b'

set -g ABBR_TIPS_REGEXES '^command (echo show) .*'
set -g ABBR_TIPS_PROMPT '[{{ .abbr }}] {{ .cmd }}'
tip 'command echo show x' '[short] echo show'
tip 'echo show x'
tip 'echo show' '[short] echo show'
set -a __ABBR_TIPS_KEYS stale
set -a __ABBR_TIPS_VALUES 'echo stale'
emit abbr_tips_update
contains -- stale $__ABBR_TIPS_KEYS
and fail 'update kept stale entries'
check_cache
tip 'echo show' '[short] echo show'
bind --user -M default enter execute
set -l custom_enter (bind --user -s -M default enter)
emit abbr_tips_uninstall
test "$(bind --user -s -M default space)" = "$original_space"
or fail 'lost existing space binding'
test "$(bind --user -s -M default enter)" = "$custom_enter"
or fail 'lost subsequent enter binding'
for key in space enter ctrl-j
    bind --user -s -M insert $key | string match -q '*__abbr_tips_mark*'
    and fail "uninstall left an insert mode binding for $key"
end
functions -q __abbr_tips
and fail 'uninstall left the handler active'
for name in __ABBR_TIPS_KEYS __ABBR_TIPS_VALUES
    set -q $name
    and fail "uninstall left $name"
end
echo 'fish-abbreviation-tips tests passed'
