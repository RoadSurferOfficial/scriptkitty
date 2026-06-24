#!/bin/bash

_scriptkitty_completions() {
    # 1. Instantly kill all default fallbacks so Bash cannot leak strings
    COMPREPLY=()

    # 2. Only run completion for the literal word directly following 'fix'
    if [ "${#COMP_WORDS[@]}" -gt 2 ]; then
        return 0
    fi

    local cache_file="/tmp/fix_latest_cache.txt"

    # 3. Read the exact suggestions out of our clean cache file
    if [[ -s "$cache_file" ]]; then
        local suggestions
        suggestions=$(cat "$cache_file")
        local cur="${COMP_WORDS[COMP_CWORD]}"

        # If the user is typing file paths with slashes, abort safely
        if [[ "$cur" == *"/"* ]]; then
            return 0
        fi

        # Strictly populate the reply array matching the current word fragment
        IFS=$'\n' COMPREPLY=( $(compgen -W "$suggestions" -- "$cur") )
    fi

    return 0
}

# 4. Strict Reset: Strip ALL options (-o default, etc.) away from the hook.
# Removing the options completely forces Bash to treat 'fix' as a closed sandbox.
complete -r fix 2>/dev/null || true
complete -F _scriptkitty_completions fix
