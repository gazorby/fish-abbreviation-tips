# fish-abbreviation-tips [![Generic badge](https://img.shields.io/badge/Version-v0.5.1-<COLOR>.svg)](https://shields.io/) [![Generic badge](https://img.shields.io/badge/fish->=4.0.0-red.svg)](https://shields.io/) [![Generic badge](https://img.shields.io/badge/license-MIT-lightgrey.svg)](https://shields.io/)

[![asciicast](https://asciinema.org/a/322043.svg)](https://asciinema.org/a/322043)

It helps you remember abbreviations and aliases by displaying tips when you can use them.

## ✅ Requirements

- [fish](https://github.com/fish-shell/fish-shell) 4.0.0+

## 🚀 Install

Install using [Fisher](https://github.com/jorgebucaran/fisher):

```fish
fisher install gazorby/fish-abbreviation-tips
```

## How it works

- The first ordinary command builds an index using the current shell's definitions.
  The index stays in memory for this session and is never exported to child processes.
- Commands starting with `abbr`, `alias`, `functions` or `source` refresh the index.
  Run `__abbr_tips_init` to refresh after indirect changes.
- Exact matches have priority. Otherwise the plugin tries successively shorter
  prefixes of up to 16 space-separated words. For duplicates it uses the first
  match in Fish's listing, with abbreviations before aliases.
- Only literal abbreviations that can start a command are indexed. Regex,
  function, cursor and command-scoped abbreviations are skipped. Alias discovery
  skips the `fish_` and `__fish_` namespaces to avoid loading Fish's built-in helpers.
- Space, Enter and Ctrl-J bindings track expansion in default and insert modes.
  Existing custom bindings take priority, so a shortcut expanded by a custom
  binding may still trigger a reminder.

## Customize

Set these in `config.fish` or interactively. All are optional.

```fish
# The default template. Backslash escapes apply only to the template.
set -g ABBR_TIPS_PROMPT "\n💡 \e[1m{{ .abbr }}\e[0m => {{ .cmd }}"

# Allow abbreviation tips when git is a wrapper function.
set -g ABBR_TIPS_ALIAS_WHITELIST git

# Replace prefix matching with ordered patterns. Use capture group 1.
set -g ABBR_TIPS_REGEXES '^command (git status)(?: |$)' '^(git [^ ]+) '
```

Use `set -g ABBR_TIPS_REGEXES` with no values for exact matches only.
Erase the variable to restore prefix matching.

## Test

```sh
fish --no-config tests/run.fish
```

The suite runs the checkout in a temporary home. It needs no plugin manager.

You can also run the same suite with `fishtape tests/test-fish4.fish`.

## 💭 Inspiration

Inspired by [zsh-fast-alias-tips](https://github.com/sei40kr/zsh-fast-alias-tips) and [alias-tips](https://github.com/djui/alias-tips) zsh plugins

## 📝 License

[MIT](https://github.com/Gazorby/fish-abbreviation-tips/blob/master/LICENSE)
