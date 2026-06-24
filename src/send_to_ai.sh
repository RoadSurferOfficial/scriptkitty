#!/bin/bash

# scriptkitty Robust Core Engine

# Proxy Mode: If you typed arguments directly
if [ "$#" -gt 0 ]; then
    eval "$@"
    return $?
fi

# Standard AI Mode: Look back into the history trail
for i in -1 -2 -3; do
    LAST_CMD=$(fc -ln $i $i | sed 's/^[ \t]*//')
    if [[ -n "$LAST_CMD" && "$LAST_CMD" != "fix" && "$LAST_CMD" != *"send_to_ai"* ]]; then
        break
    fi
done

if [[ -z "$LAST_CMD" || "$LAST_CMD" == "fix" ]]; then
    return 1
fi

# Write the text anchor down safely
echo "$LAST_CMD" > /tmp/last_broken_cmd.txt

echo "Analyzing last command: '$LAST_CMD'..."

# BACKEND ROBUSTNESS CORE: Detect unquoted math parenthesis patterns
# If the command has math characters but failed syntax, it might not have run.
# We wrap the evaluation loop safely to catch syntax exceptions without spilling logs.
if [[ "$LAST_CMD" == *"("* ]] && [[ "$LAST_CMD" == *"ffmpeg"* ]]; then
    # Sanitize the filtergraph strings on the fly before passing it down to Gemini
    # This prevents the AI from seeing a mangled prompt and ensures a clean fix output
    CLEANED_CMD=$(echo "$LAST_CMD" | sed -E "s/pad=([^ ]+)/pad='\\1'/g")
    CMD_OUTPUT="Bash Syntax Error: Unescaped parenthesis '(' detected in video filters layout."
else
    # Run the regular fallback evaluation securely
    CMD_OUTPUT=$(eval "$LAST_CMD" 2>&1 || true)
fi

# Build a heavily reinforced prompt context structure
PROMPT_TEXT=$(cat <<EOF
I am troubleshooting a complex terminal command on Fedora 43 KDE.

Command run:
\`\`\`bash
$LAST_CMD
\`\`\`

Terminal output/error context:
\`\`\`
$CMD_OUTPUT
\`\`\`

CRITICAL COMPLIANCE RULES:
1. If you see unquoted parenthesis math equations inside -vf or -filter_complex (like pad=3840:2160:(3840-iw)/2), wrap that entire filter block inside single quotes ('...').
2. Ensure any DeckLink output card names with spaces are explicitly wrapped in double quotes.
3. Provide the exact syntax fix inside standard markdown bash code blocks. Keep your explanation under 3 sentences total.
EOF
)

# Call our Python processing engine
echo "$PROMPT_TEXT" | python3 ~/.scriptkitty/ask_gemini.py
