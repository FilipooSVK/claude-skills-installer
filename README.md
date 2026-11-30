<h1 align="center">Claude Skills & Plugins Installer</h1>

<p align="center">
  <strong>Automated installer and updater for Claude Desktop & Claude Code skills and plugins across macOS, Linux and Windows.</strong>
</p>

<p align="center">
  Built by <strong>FilipooSVK</strong> for repeatable local agent setup, skills management, plugins and clean workstation workflows.
</p>

<p align="center">
  <a href="https://ko-fi.com/X8X31QYP4A">
    <img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="ko-fi" />
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-macOS%20%7C%20Linux%20%7C%20Windows-blue?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Shell-Bash%20%7C%20PowerShell-lightgrey?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Target-Claude%20Desktop%20%7C%20Claude%20Code-6f42c1?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Updates-Git%20Pull%20%2F%20Sync-orange?style=for-the-badge" />
  <img src="https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge" />
</p>

---

# ⚡ Quick Install

`claude-skills-installer` downloads and updates curated repositories for **Claude Desktop** and **Claude Code** with a single command — natively via **Bash** on macOS/Linux and **PowerShell** on Windows.

The installer automatically:

- clones new repositories or updates existing ones via `git pull`,
- stores source repositories in a single clean location,
- detects Claude plugins and registers them when available,
- scans for `SKILL.md` modules and copies them into the target skills directory,
- flags `requirements.txt` or `package.json` files when additional dependencies are needed.

---

## Install

### macOS / Linux (Bash)

```bash
curl -fsSL [https://raw.githubusercontent.com/FilipooSVK/claude-skills-installer/main/install.sh](https://raw.githubusercontent.com/FilipooSVK/claude-skills-installer/main/install.sh) | bash
```

### Windows (PowerShell)

```powershell
irm [https://raw.githubusercontent.com/FilipooSVK/claude-skills-installer/main/install.ps1](https://raw.githubusercontent.com/FilipooSVK/claude-skills-installer/main/install.ps1) | iex
```

---

# ✅ Installation Verification

## Check cloned repositories

### macOS / Linux:

```bash
ls -1 ~/.claude/repos
```

### Windows (PowerShell):

```powershell
Get-ChildItem "$env:USERPROFILE\.claude\repos" -Directory | Select-Object -ExpandProperty Name
```

Expected output:

```text
graphify-claude-plugin
ponytail
agent-skills
claudex-loop
claude-skills-llm-council
```

---

## Check installed skills

### macOS / Linux:

```bash
ls -1 ~/.claude/skills
```

### Windows (PowerShell):

```powershell
Get-ChildItem "$env:USERPROFILE\.claude\skills" -Directory | Select-Object -ExpandProperty Name
```

---

## Run via Claude Desktop (Code / Task mode)

Paste this prompt into Claude Desktop (in **Code** or **Task** mode):

```text
Download and run [https://raw.githubusercontent.com/FilipooSVK/claude-skills-installer/main/install.sh](https://raw.githubusercontent.com/FilipooSVK/claude-skills-installer/main/install.sh), then review the README.md files in ~/.claude/repos/ and complete any required Python/Node dependencies or configuration.
```

---

# 📦 Included Repositories

The installer manages the following repositories:

- **Graphify Claude Plugin** — `https://github.com/Graphify-Labs/graphify-claude-plugin`
- **Ponytail** — `https://github.com/dietrichgebert/ponytail`
- **Agent Skills** — `https://github.com/addyosmani/agent-skills`
- **Claudex Loop** — `https://github.com/chaseai-yt/claudex-loop`
- **Claude Skills LLM Council** — `https://github.com/aiwithremy/claude-skills-llm-council`

---

# 🛡️ Why It Exists

Manually cloning and copying multiple agent repositories across workstations (such as a MacBook and a Windows desktop) is tedious and prone to drift.

This installer solves two core problems:

- **Cross-device repeatability** — deploy and update the exact same set of skills and plugins across macOS, Linux and Windows.
- **Clean directory separation** — source repositories stay isolated for clean updates while extracted `SKILL.md` modules are synced centrally to your active skills directory.

---

# ✨ Features

- 🔄 One-command installation and `git pull` updates
- 🖥️ Native scripts for macOS/Linux (`install.sh`) and Windows (`install.ps1`)
- 🧩 Automatic `SKILL.md` discovery and deployment to the skills folder
- 🔌 Claude plugin (`plugin.json`) detection and registration
- 📦 Dependency detection for `requirements.txt` and `package.json`
- 🗂️ Clean separation between cloned repos and active skills

---

# 🧱 Architecture

### Repository sync pipeline

```text
                ┌─────────────────────────┐
                │     Repository List     │
                │   (install.sh / .ps1)   │
                └────────────┬────────────┘
                             │
                             ▼
                ┌─────────────────────────┐
                │  git clone / git pull   │
                │     ~/.claude/repos     │
                └────────────┬────────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
  plugin.json          SKILL.md files     requirements.txt /
  (Claude plugin)      (up to depth 4)    package.json (notice)
        │                    │
        ▼                    ▼
  claude plugin      ~/.claude/skills/
     install         (active skills)
```

---

# 📁 Storage Paths

### macOS / Linux

```text
~/.claude/repos/     # cloned source repositories
~/.claude/skills/    # extracted directories containing SKILL.md
```

### Windows

```text
%USERPROFILE%\.claude\repos\     # cloned source repositories
%USERPROFILE%\.claude\skills\    # extracted directories containing SKILL.md
```

---

# 🐧 Supported Platforms

| Platform | Script | Status |
|---|---|---|
| macOS | `install.sh` | ✅ Supported |
| Linux | `install.sh` | ✅ Supported |
| Windows (PowerShell) | `install.ps1` | ✅ Supported |

---

# 🛠️ Running From Source

Clone the repository:

```bash
git clone [https://github.com/FilipooSVK/claude-skills-installer.git](https://github.com/FilipooSVK/claude-skills-installer.git)
cd claude-skills-installer
```

Run on macOS / Linux:

```bash
chmod +x install.sh
./install.sh
```

Run on Windows (PowerShell):

```powershell
.\install.ps1
```

---

# ⚠️ Important Notes

- This script clones repositories and copies skill files locally — always inspect each repository's `README.md`, dependencies, required API keys and permissions before running third-party scripts.
- Certain tools (such as `claude-skills-llm-council` or agent loops/plugins) may require additional environment variables or package installations.
- `git` must be installed and available in your system `PATH`.

---

# 🗺️ Roadmap

### ✅ Completed

- Bash installer and updater for macOS / Linux
- PowerShell installer and updater for Windows
- Automatic `SKILL.md` discovery and syncing
- Plugin detection and dependency notices

### 🔜 Next

- External repository manifest / JSON configuration file
- Optional automated dependency installation flags
- Enhanced update diff summaries

---

# 🤝 Contributing

Suggestions, fixes and improvements are welcome via **GitHub Issues** or **Pull Requests**.

---

# 🧭 Project

Maintained by **FilipooSVK**.

> **One command. Repeatable state. Clean workstation.**

---

# 📄 License

MIT License. See `LICENSE` for details.
