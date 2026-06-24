import os
import sys
import re
from google import genai
from rich.console import Console
from rich.markdown import Markdown
from rich.live import Live

if "GEMINI_API_KEY" not in os.environ:
    sys.exit(1)

# Static file path eliminates hash calculation mismatches entirely
cache_file = "/tmp/fix_latest_cache.txt"

console = Console()
input_text = sys.stdin.read()
client = genai.Client()

console.print("\n[bold cyan]─" * 40 + " Gemini Streaming " + "─" * 40 + "[/bold cyan]")

try:
    response_stream = client.models.generate_content_stream(
        model='gemini-2.5-flash',
        contents=input_text,
    )

    full_text = ""
    with Live(console=console, auto_refresh=False) as live:
        for chunk in response_stream:
            if chunk.text:
                full_text += chunk.text
                live.update(Markdown(full_text, code_theme="monokai"))
                live.refresh()

    # Extract commands directly from the raw content
    commands = re.findall(r'```(?:bash|sh)?\n(.*?)\n```', full_text, re.DOTALL)
    if not commands:
        commands = re.findall(r'`([^`\n]+)`', full_text)

    with open(cache_file, "w") as f:
        found_any = False
        if commands:
            for cmd_block in commands:
                for line in cmd_block.strip().split('\n'):
                    line_clean = line.strip()
                    if line_clean and not line_clean.startswith('#'):
                        f.write(line_clean + "\n")
                        found_any = True

        if not found_any:
            for line in full_text.split('\n'):
                line_clean = line.strip()
                if any(line_clean.startswith(x) for x in ['sudo ', 'git ', 'cd ', 'ls ', 'systemctl ', 'dnf ', 'pip ', 'ffmpeg ']):
                    f.write(line_clean + "\n")

except Exception as e:
    console.print(f"[bold red]AI Engine Error:[/bold red] {e}")

console.print("[bold cyan]─" * 98 + "[/bold cyan]\n")
