# WSL Bootstrap Tool 🚀

A lightweight automation tool to instantly create, configure, and launch fresh Linux development environments on Windows.

## 📖 Overview

Setting up a new WSL (Windows Subsystem for Linux) instance usually involves repetitive manual steps: installing the distro, creating a user, setting permissions, and configuring VS Code.

This tool automates the entire lifecycle:
1.  **Clones** a base distribution (e.g., AlmaLinux, Ubuntu) to create a reusable "Gold Master" image.
2.  **Creates** a new, isolated instance with a unique name (e.g., `Project-Gemini`).
3.  **Configures** a user account, sets the hostname, and enables Systemd.
4.  **Launches** Visual Studio Code and a Terminal connected to the new instance instantly.

---

## 🛠️ Pre-Requisites

Before running the script, ensure you have the following:

* **Windows 10 or 11** (with WSL 2 enabled).
* **PowerShell** (Running as Administrator).
* **Visual Studio Code** installed on Windows.
* **WSL Extension** for VS Code (id: `ms-vscode-remote.remote-wsl`).

---

## 💡 Key Concepts

To understand how this tool works, it helps to distinguish between a **Base Distro** and an **Instance**.

| Concept | Description |
| :--- | :--- |
| **Base Distro** | The "Factory Default" Linux installation (e.g., `AlmaLinux-9`). We download this once and keep it pure. We never work directly inside this. |
| **Base Image** | A snapshot (`.tar` file) of the Base Distro. The script creates this automatically. It acts as a "cookie cutter" to stamp out new copies. |
| **Instance** | A working copy created from the Base Image (e.g., `Project-A`, `Project-B`). This is where you do your actual coding. |

> **Why do this?**
> If you break your `Project-A` instance, you can delete it and create `Project-A-v2` in seconds without downloading Linux again.

---

## 🚀 Usage

### 1. Setup (One Time)
Ensure your folder structure looks like this:
```text
wsl-bootstrap/
├── scripts/
│   ├── new-instance.ps1   # The Main Controller
│   └── setup-user.sh      # The Linux Configuration Logic
└── backups/               # (Created automatically) Stores .tar images
```

### 2. Run the Tool
1. Open Powershell as Administrtor
2. Naviagte to project folder
```ps
cd C:\path\to\wsl-bootstrap
```
3. Run the script
```ps
.\scripts\new-instance.ps1
```

### 3. Follow the Prompts
The script is interactive. You will be asked to:

1. Select a Base Flavor: Choose the Linux version (e.g., AlmaLinux-9).
    * Note: If it's missing, the script will offer to install it for you.
2. Name your Instance: Give your project a unique name (e.g., Gemini-App).
3. Create a User: Enter your desired username.

### 4. Start Coding
Once finished, the tool will automatically:

1. Set your default password to password.
2. Open a Terminal window logged into the new instance.
3. Open VS Code connected to the new instance.

## ⚠️ Troubleshooting

1. **"Base distro not installed"** loop If the script says the distro is missing but you know it's there, try running wsl --list manually. If the name matches exactly, ensure you are running PowerShell as Administrator.

2. **"File not found" / "Syntax Error"** This usually happens if Windows line endings (CRLF) get into the Linux script. The script includes a dos2unix auto-fixer to handle this.

## 📂 Configuration
1. **Instance Location:** Default is C:\WSL\. You can change $InstallPath in new-instance.ps1.

2. **Backups:** Stored in ..\backups relative to the script.