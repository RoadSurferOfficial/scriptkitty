#!/bin/bash

# SAFE PROXY EXECUTION: Peels 'fix ' off and runs the command natively
if [ "$#" -gt 0 ]; then
    eval "$@"
    return $?  # Use return, NEVER exit inside a sourced script!
fi

# Standard AI Streaming Mode (Runs if you type plain 'fix')
for i in -1 -2 -3; do
    LAST_CMD=$(fc -ln $i $i | sed 's/^[ \t]*//')
    if [[ -n "$LAST_CMD" && "$LAST_CMD" != "fix" && "$LAST_CMD" != *"send_to_ai"* ]]; then
        break
    fi
done

if [[ -z "$LAST_CMD" || "$LAST_CMD" == "fix" ]]; then
    return 1
fi

echo "$LAST_CMD" > /tmp/last_broken_cmd.txt

echo "Analyzing last command: '$LAST_CMD'..."
CMD_OUTPUT=$(eval "$LAST_CMD" 2>&1)

PROMPT_TEXT=$(cat <<EOF
I am troubleshooting a terminal command on Fedora 43 KDE.

Command run:
\`\`\`bash
$LAST_CMD
\`\`\`

Output/Error message:
\`\`\`
$CMD_OUTPUT
\`\`\`

Please explain briefly what went wrong and give me the exact syntax to fix it. Wrap your terminal command corrections inside code blocks. Keep it concise.
EOF
)

echo "$PROMPT_TEXT" | python3 ~/ask_gemini.py
