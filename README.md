# Linux Utilities Toolbox

> An interactive Bash-based utility toolkit for Linux system administration, drive wiping, and local command reference generation.

> ⚠️ **WARNING:** This toolkit contains data-destructive utilities (`SDX Wiper`). Use root-level execution and disk commands with caution.

---

## 🛠️ Included Tools

| Tool Name | Script | Description |
| :--- | :--- | :--- |
| **SDX Wiper** | `sdxwiper.sh` | Wipes connected drives or partitions using hardware `TRIM` / `blkdiscard` (for SSDs/NVMe) or `dd` zero-fill with active root protection. |
| **Initial Command Maker** | `autocommandcode.sh` | Scans binaries in your system `$PATH`, parses `man` page summaries/examples, and builds local cheat sheet files. |
| **Cheatsheet Reader** | `cheatsheet.sh` | Interactive searchable database that uses `grep` to quickly query through saved terminal command references. |

---

## 📦 System Dependencies

Ensure the following system utilities are installed on your Linux distribution before running the suite:

* **Core Shell:** `bash`, `sudo`
* **Disk Management (`util-linux` package):** `lsblk`, `wipefs`, `blkdiscard`, `findmnt`
* **Core Utilities:** `grep`, `sed`, `awk`, `tr`, `dd`
* **Documentation Tools:** `man-db` (`man`, `whatis`), `col`

**Install Dependencies (Debian / Ubuntu / Kali):**
~~~bash
sudo apt update && sudo apt install -y util-linux man-db coreutils
~~~

**Install Dependencies (Arch Linux):**
~~~bash
sudo pacman -S util-linux man-db coreutils
~~~

---

## 🚀 Installation, Setup, & Usage

Follow these steps to set up the workspace, make the `toolbox` command executable from anywhere, and start using the tools.

**1. Clone the Repository**
~~~bash
git clone https://github.com/Markisen202/project-1.git
cd project-1
~~~

**2. Make Scripts Executable**
Grant execution permissions to the main entry point and module scripts:
~~~bash
chmod +x program_tool/main-tool.sh
chmod +x program_tool/modules/*.sh
~~~

**3. Create a System-Wide Command**
To run the toolkit from any directory by simply typing `toolbox`, create a symbolic link pointing to your main script:
~~~bash
sudo ln -s "$(pwd)/program_tool/toolbox.sh" /usr/local/bin/toolbox
~~~

**4. Launch the Toolbox**
Simply type the command below in your terminal. The script will automatically request `sudo` access if not executed as root:
~~~bash
toolbox
~~~

**5. Generate and Search Your Command Database**
* Run option `1` (`initial terminal command maker`) once to generate your command documents.
* Run option `3` (`Cheatsheet`) and type any keyword to search your newly generated commands and examples.
