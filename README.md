# scriptkitty 🐱💻

An AI-powered terminal shortcut tool for Fedora Linux. It captures your last broken command error string, streams a highlighted solution live via Google Gemini API, and updates your `Tab` key completion selections instantly for swift corrections.

## Features
- **Headless Pipeline**: No web browser windows required.
- **Dynamic Live Streams**: Solution output builds inline via `rich` theme styles.
- **Zero-Internet Tab Cycles**: Tab keys respond instantly using local cache.
- **Proxy Execution Mode**: Type `fix <command>` to strip the helper hook and run directly.

## Installation

1. Clone this repository directly onto your local machine:
   ```bash
   git clone https://github.com
   cd scriptkitty
   ```

2. Execute the automated script installer:
   ```bash
   chmod +x install.sh
   ./install.sh
   ```

3. Bind your free Google AI Studio Key token to your profile structure:
   ```bash
   echo 'export GEMINI_API_KEY="AIzaSyYourKeyHere"' >> ~/.bashrc
   source ~/.bashrc
   ```

## Usage
Run any broken command string, then immediately deploy your engine:
```bash
\$ ffmpeg -notaflag
Unrecognized option 'notaflag'.

\$ fix
[Gemini Streams instructions and code corrections here]

\$ fix [PRESS TAB KEY]
# Autocompletes immediately to: fix ffmpeg
```
