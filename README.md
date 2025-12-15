# WSL Bootstrap

A lightweight tool to create multiple, isolated instances of any Linux distribution (Ubuntu, AlmaLinux, Debian, etc.) on Windows Subsystem for Linux (WSL).

## 🚀 Why use this?
By default, the Microsoft Store only allows one instance of a distribution. **WSL Bootstrap** allows you to:
1.  **Clone** a base image (e.g., `AlmaLinux-9`) indefinitely.
2.  **Isolate** client projects (e.g., `Project-A`, `Personal-Dev`) into their own environments.
3.  **Automate** user creation and permissions setup.

## 📋 Prerequisites
* Windows 10 or 11.
* WSL 2 enabled (`wsl --install`).
* PowerShell.
* Visual Studio Code.

## 🛠️ Usage

### 1. Clone the Repo
```powershell
git clone [https://github.com/yourusername/wsl-bootstrap.git](https://github.com/yourusername/wsl-bootstrap.git)
cd wsl-bootstrap
```

### 2. Run the Bootstrap script
.\scripts\new-instance.ps1