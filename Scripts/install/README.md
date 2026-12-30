# GEN Framework installer

Cross-platform installer under `Common/Scripts/install`. Use it to clone or update the GEN tree, install the Android SDK/NDK, install the host Arm GNU Toolchain for STM32, download the microcontroller libraries for STM32 and ESP32, install the host ESP-IDF tools for ESP32, and compile Examples, Tests, or Utilities.

| Host | Launcher |
|------|----------|
| Windows | `install.bat` |
| Linux / WSL | `install.bash` |

Both launchers call `install.py`. Commands are **uppercase**; the framework path must be an **absolute** path.

```text
install.bat  <COMMAND> <TARGET> <absolute_path>     (Windows)
install.bash <COMMAND> <TARGET> <absolute_path>     (Linux / WSL)
```

Run with no arguments to print the built-in help.

---

## Recommended directory layout

Keep your own applications **outside** the GEN Framework install tree. GEN is a shared dependency; projects should sit beside it (or in sibling groups), never inside it.

The folder that holds GEN can use any name (`GENFrameWork`, `GEN_FrameWork`, `genframework`, …).

### Option A — GEN next to your projects

```text
Projects/
├── ProjectGroup/
│   ├── ProjectX/
│   └── ProjectY/
├── Project1/
├── Project2/
└── GENFrameWork/                 ← framework install path
    ├── Common/
    ├── GEN/
    ├── ThirdPartyLibraries/
    ├── Examples/
    ├── Resources/
    ├── Tests/
    ├── Utilities/
    └── Documents/
```

### Option B — GEN as a sibling of the projects folder

```text
├── Projects/
│   ├── ProjectGroup/
│   │   ├── ProjectX/
│   │   └── ProjectY/
│   ├── Project1/
│   └── Project2/
└── GENFrameWork/                 ← framework install path
    ├── Common/
    ├── GEN/
    ├── ThirdPartyLibraries/
    ├── Examples/
    ├── Resources/
    ├── Tests/
    ├── Utilities/
    └── Documents/
```

### Do not do this

```text
GENFrameWork/
├── Common/
├── GEN/
├── …
└── MyApp/                        ← ✗ project inside GEN — do not
```

**Do not** place a project inside the directory where you install or download GEN Framework. That mixes your code with framework repos, complicates updates (`UPDATE GEN`), and breaks the expected layout of the cloned repositories.

Each project should point at GEN through its own CMake/`GEN_DIRECTORY` (or equivalent) relative path, from a location **outside** the framework root.

---

## Prerequisites

### Common (Windows and Linux)

- **Git** (HTTPS clone/pull from GitLab)
- **Python 3** available as `python` (Windows) or `python3` / `python` (Linux)

Source repositories: `https://gitlab.genframework.com/gen_framework` (branch `develop`).

### Windows (native compile)

Native `COMPILE` uses the Microsoft toolchain:

- **Visual Studio 2022** with C++ desktop workload (MSVC, Windows SDK)
- **CMake** (used by the GEN compile scripts)

For **STM32** builds on Windows you also need the host Arm GNU Toolchain (`arm-none-eabi-gcc` on PATH), the same way Visual Studio supplies the Windows compiler. Install it with `INSTALL ARM_GNU_TOOLCHAIN` (winget `Arm.GnuArmEmbeddedToolchain`) or with STM32CubeCLT.

For **ESP32** builds on Windows you also need the host ESP-IDF tools. Install them with `INSTALL ESP_IDF_TOOLCHAIN`.

For **Android** builds on Windows you also need:

- A **JDK 17+**. If missing or too old, the Android installer installs Microsoft OpenJDK 17 under `ThirdPartyLibraries\jdk`
- Android SDK/NDK for Windows under `ThirdPartyLibraries` (via `INSTALL GEN` or `INSTALL ANDROID_NDK-SDK`)

`DOCKER` is **not** used on Windows; `compile.bat` drives local MSVC builds.

### Linux / WSL (Docker compile)

`COMPILE` on Linux is invoked with **`DOCKER`**. You need:

- **Docker** installed and working for your user (`docker build` / `docker run`)
- On **WSL2**, a working Docker setup (Docker Desktop with WSL integration, or Docker Engine inside the distro)
- Enough disk space for compiler images (`gen_compiler_image_*`)

STM32 Docker images install `gcc-arm-none-eabi` from Debian packages, the same way INTEL64 images install the ARM Linux cross compilers. See `Common/Scripts/linux_dependency_installers/install_build_STM32.sh`.

For **ESP32** builds on Linux/WSL, install the host ESP-IDF tools with `INSTALL ESP_IDF_TOOLCHAIN`.

For **Android** builds on Linux/WSL you also need:

- A **JDK 17+**. If missing or too old, the Android installer installs Microsoft OpenJDK 17 under `ThirdPartyLibraries/jdk`
- Android SDK/NDK for Linux under `ThirdPartyLibraries` (via `INSTALL GEN` or `INSTALL ANDROID_NDK-SDK`)

**Why Docker on Linux is recommended:** compilation is better when each target platform runs in its own container (toolchains isolated per platform: `INTEL64`, `ARM64`, `RPI64`, Android, …). That keeps multiplatform builds reproducible and avoids mixing host packages for every architecture. Installing Docker on Linux (or WSL) is strongly advised if you will use this installer to compile.

The framework tree is mounted into the container at the **same absolute host path**. Any folder name is fine (for example `/home/[user]/genframework`); it does not have to be called `GEN_FrameWork`.

---

## 1. Download GEN (`INSTALL GEN` / `INSTALL GEN_NOTANDROID`)

Creates the target directory if needed and clones all framework repositories on `develop` over HTTPS:

`Common`, `GEN`, `ThirdPartyLibraries`, `Examples`, `Resources`, `Tests`, `Utilities`, `Documents`

Before cloning, the installer prints the latest GEN version from remote tags.

After cloning, the installer ensures **user write permission** on the whole tree (files and directories).

**By default**, after that, `INSTALL GEN` also installs the host Android SDK/NDK into `ThirdPartyLibraries` (Windows flavor on Windows, Linux flavor on Linux/WSL). Licenses are accepted automatically (non-interactive). If no suitable **JDK 17+** is present, Microsoft OpenJDK 17 is installed under `ThirdPartyLibraries/jdk`.

**By default**, `INSTALL GEN` then installs the microcontroller libraries `ESP32`, `STM32_F0`, `STM32_F4` and `STM32_WB`. A package that is already present and valid is left unchanged. Other STM32 series are installed only when selected.

Use `INSTALL GEN_NOTANDROID` to skip the Android SDK/NDK. The default microcontroller libraries are still installed.

Choose an absolute path that matches one of the recommended layouts above (GEN as a peer of your projects, not a parent of them).

### Windows

```bat
install.bat INSTALL GEN C:\Projects\GENFrameWork
install.bat INSTALL GEN_NOTANDROID C:\Projects\GENFrameWork
```

### Linux / WSL

```bash
./install.bash INSTALL GEN /home/[user]/Projects/genframework
./install.bash INSTALL GEN_NOTANDROID /home/[user]/Projects/genframework
```

Notes:

- The path must not already contain those repo folders (or the command fails).
- Use an absolute path.
- After install, further commands must use the **same** path.

---

## 2. Update GEN (`UPDATE GEN`)

Requires that the target directory already exists. Runs `git fetch` / `checkout develop` / `pull` on each repository, shows the latest GEN tag first, then re-applies user write permissions on the whole tree.

### Windows

```bat
install.bat UPDATE GEN C:\Projects\GENFrameWork
```

### Linux / WSL

```bash
./install.bash UPDATE GEN /home/[user]/Projects/genframework
```

---

## 3. Android SDK / NDK (`INSTALL ANDROID_NDK-SDK`)

Already run at the end of `INSTALL GEN`. Use this command to install or refresh the SDK/NDK alone (for example after `INSTALL GEN_NOTANDROID`, or to reinstall).

The GEN compile scripts enable Android automatically when a matching host SDK/NDK is present under `ThirdPartyLibraries`.

Requires:

- `<absolute_path>/ThirdPartyLibraries` already present
- Scripts at `<absolute_path>/Common/Scripts/android_ndk-sdk`
- A **JDK 17+** (host JDK if suitable; otherwise Microsoft OpenJDK 17 is installed under `ThirdPartyLibraries/jdk`)

Android SDK licenses are accepted **automatically** (non-interactive); the installer does not prompt.

The installer runs the host-specific script:

| Host | Script used | Installs into |
|------|-------------|-----------------|
| Windows | `InstallAndroidNDK-SDK.bat` | `ThirdPartyLibraries\android-sdk` and `android-ndk` (Windows flavor) |
| Linux / WSL | `InstallAndroidNDK-SDK.bash` | same folders (Linux flavor) |

Only **one** host flavor can live in those folders at a time. Install on the OS where you compile.

### Windows

```bat
install.bat INSTALL ANDROID_NDK-SDK C:\Projects\GENFrameWork
```

### Linux / WSL

```bash
./install.bash INSTALL ANDROID_NDK-SDK /home/[user]/Projects/genframework
```

---

## 4. Arm GNU Toolchain (`INSTALL ARM_GNU_TOOLCHAIN`)

Installs the host `arm-none-eabi` compiler used by `TARGET=STM32`. The toolchain stays on the machine, like Visual Studio or `gcc-arm-linux-gnueabihf`; it is not copied into `ThirdPartyLibraries`.

The installer uses the host where it is launched, the same way Android SDK/NDK picks the Windows or Linux flavor:

| Host | Install method | Result |
|------|----------------|--------|
| Windows | winget `Arm.GnuArmEmbeddedToolchain` | `arm-none-eabi-gcc` on the host |
| Linux / WSL | apt `gcc-arm-none-eabi` + newlib/libstdc++ | `arm-none-eabi-gcc` on the host |
| Linux Docker | `install_build_STM32.sh` / INTEL64 image | compiler inside `gen_compiler_image_*` |

STM32 builds use a single output directory: `CMake/Build/Microprocessors/STM32`. Compile on the OS where the Arm GNU Toolchain was installed. If you later compile STM32 from the other host (Windows vs WSL/Linux), delete that `Build/Microprocessors/STM32` directory first so CMake can create a new cache.

### Windows

```bat
install.bat INSTALL ARM_GNU_TOOLCHAIN C:\Projects\GENFrameWork
```

### Linux / WSL

```bash
./install.bash INSTALL ARM_GNU_TOOLCHAIN /home/[user]/Projects/genframework
```

---

## 5. MicroControler libraries (`INSTALL`, `UPDATE`, `CHECK`)

Installs, refreshes or validates the microcontroller libraries in `ThirdPartyLibraries`. The installer calls `Common/Scripts/MicroControler/microcontroler.bat` on Windows and `microcontroler.bash` on Linux / WSL. Both use `microcontroler.py` and the package list in `microcontroler.cfg`. Windows and Linux use the same commands and the same selectors.

Commands are uppercase:

- `INSTALL` installs the selector. A package that is present and valid is left unchanged.
- `UPDATE` replaces the selected packages and installs them again.
- `CHECK` validates the selector and does not download.

Selectors:

- `STM32` selects every supported STM32 HAL1 package. It does not select ESP32.
- `ESP32` selects `esp-idf`.
- `STM32_F0` selects one STM32 HAL1 package. The same form selects the other series: `STM32_C0`, `STM32_F1`, `STM32_F2`, `STM32_F3`, `STM32_F4`, `STM32_F7`, `STM32_G0`, `STM32_G4`, `STM32_H5`, `STM32_H7`, `STM32_H7RS`, `STM32_L0`, `STM32_L1`, `STM32_L4`, `STM32_L5`, `STM32_N6`, `STM32_U0`, `STM32_U3`, `STM32_U5`, `STM32_WB`, `STM32_WB0`, `STM32_WBA`, `STM32_WL`, `STM32_WL3`.

STM32 HAL1 packages go to `ThirdPartyLibraries/STM32`. The script clones the official ST repository and initializes the HAL, CMSIS device and USB device library submodules. Other BSP and middleware submodules stay uninitialized. HAL2 packages (`STM32CubeC5`, `STM32CubeG5`, `STM32CubeH7P`) are not downloaded.

The ESP32 library is the ESP-IDF release pinned in `ThirdPartyLibraries/README.md`, currently v6.1.1, stored in `ThirdPartyLibraries/esp-idf`. The script downloads the official release zip, which already includes the submodules, and leaves the tree in the same form GEN already uses: submodule contents in place, git metadata omitted, `version.txt` recording the release. Host compilers and the ESP-IDF Python environment stay with `INSTALL ESP_IDF_TOOLCHAIN`.

`INSTALL GEN`, with no other selector, installs the default set `ESP32`, `STM32_F0`, `STM32_F4` and `STM32_WB`. Use the selectors above to install any other supported library.

### Windows

```bat
install.bat INSTALL STM32 C:\Projects\GENFrameWork
install.bat INSTALL STM32_F0 C:\Projects\GENFrameWork
install.bat INSTALL ESP32 C:\Projects\GENFrameWork
install.bat CHECK STM32 C:\Projects\GENFrameWork
install.bat UPDATE STM32_F0 C:\Projects\GENFrameWork
```

### Linux / WSL

```bash
./install.bash INSTALL STM32 /home/[user]/Projects/genframework
./install.bash INSTALL STM32_F0 /home/[user]/Projects/genframework
./install.bash INSTALL ESP32 /home/[user]/Projects/genframework
./install.bash CHECK STM32 /home/[user]/Projects/genframework
./install.bash UPDATE STM32_F0 /home/[user]/Projects/genframework
```

---

## 6. ESP-IDF Toolchain (`INSTALL ESP_IDF_TOOLCHAIN`)

Installs the host ESP-IDF tools used by `TARGET=ESP32`: the Xtensa and RISC-V cross compilers (`xtensa-esp-elf-gcc`, `riscv32-esp-elf-gcc`) and the ESP-IDF Python environment. The tools stay on the machine, like the Arm GNU Toolchain; they are not copied into `ThirdPartyLibraries`.

Requires:

- Git and a Python version supported by that ESP-IDF release (Python 3.10 or newer for ESP-IDF v6.1.1)
- On Linux, the `venv` module for that Python

If `<absolute_path>/ThirdPartyLibraries/esp-idf` is missing, this command first downloads that release with `INSTALL ESP32`. It then checks that every submodule declared in `.gitmodules` is present.

The installer reads the ESP-IDF version from that folder, checks every submodule declared in `.gitmodules`, and runs `tools/idf_tools.py install` and `install-python-env`. The tools are stored under `IDF_TOOLS_PATH`, by default `~/.espressif`. After installation it runs both compilers and checks the Python environment. Running the command again keeps tools that are already installed.

ESP32 builds use a single output directory: `CMake/Build/Microprocessors/ESP32`. Compile on the OS where the ESP-IDF tools were installed. If you later compile ESP32 from the other host (Windows vs WSL/Linux), delete that `Build/Microprocessors/ESP32` directory first so CMake can create a new cache.

The tools are not added to the persistent PATH. GEN builds find them through `Common/CMake/Toolchains/esp32.toolchain.cmake`. To use them directly in a shell session, load the export script of `<absolute_path>/ThirdPartyLibraries/esp-idf` (`export.bat` on Windows, `. ./export.sh` on Linux / WSL).

### Windows

```bat
install.bat INSTALL ESP_IDF_TOOLCHAIN C:\Projects\GENFrameWork
```

### Linux / WSL

```bash
./install.bash INSTALL ESP_IDF_TOOLCHAIN /home/[user]/Projects/genframework
```

---

## 7. Compile Examples, Tests, Utilities, or all (`COMPILE`)

Uses `<absolute_path>/Common/Scripts/compile` (`compile.bat` / `compile.bash`).

On each run the installer:

1. Reads the current `listapp.txt` from that tree (the list can change over time)
2. Filters applications by folder (`Examples`, `Tests`, `Utilities`, or all)
3. Calls compile with only those app names

| Target | What gets compiled |
|--------|--------------------|
| `EXAMPLES` | Entries under `Examples/` in `listapp.txt` |
| `TESTS` | Entries under `Tests/` |
| `UTILITIES` | Entries under `Utilities/` |
| `ALL` | Every entry in `listapp.txt` |

### Windows

Native MSVC compile (no `DOCKER`):

```bat
install.bat COMPILE EXAMPLES   C:\Projects\GENFrameWork
install.bat COMPILE TESTS      C:\Projects\GENFrameWork
install.bat COMPILE UTILITIES  C:\Projects\GENFrameWork
install.bat COMPILE ALL        C:\Projects\GENFrameWork
```

Typical platforms include `INTEL32` / `INTEL64`. Android platforms are added when the Windows Android SDK/NDK is installed. `STM32` and `ESP32` are added when the default microcontroller libraries are present. The project `CMakeLists.txt` chooses the micro. `STM32CubeF0` is the library used when that project selects `STM32_F072_FEATURE`.

### Linux / WSL

Compile is called with **`DOCKER`** (one image/container path per platform — preferred for multiplatform builds):

```bash
./install.bash COMPILE EXAMPLES   /home/[user]/Projects/genframework
./install.bash COMPILE TESTS      /home/[user]/Projects/genframework
./install.bash COMPILE UTILITIES  /home/[user]/Projects/genframework
./install.bash COMPILE ALL        /home/[user]/Projects/genframework
```

Typical platforms include `INTEL64`, `ARM64`, `RPI64`, and Android when the Linux SDK/NDK is installed. `STM32` and `ESP32` are added when the default microcontroller libraries are present. `STM32` uses its Docker image. `ESP32` compiles on the host with the ESP-IDF tools, because the Linux compile images do not include that toolchain. The first run builds Docker images and can take a long time.

---

## Suggested flow

1. Decide the folder layout (GEN beside your projects; never put apps inside GEN).
2. Install prerequisites for your host (Git, Python; plus VS 2022 on Windows, or Docker on Linux/WSL). A JDK 17+ is pulled automatically by the Android installer when missing.
3. `INSTALL GEN` into an absolute path (clones repos, installs host Android SDK/NDK, and installs the default microcontroller libraries `ESP32`, `STM32_F0`, `STM32_F4` and `STM32_WB`). Use `INSTALL GEN_NOTANDROID` to skip Android.
4. Optional later: `INSTALL ANDROID_NDK-SDK` to refresh Android tools alone.
5. `COMPILE EXAMPLES` (or `TESTS` / `UTILITIES` / `ALL`).
6. Later: `UPDATE GEN` then compile again as needed.


---

## Quick reference

```bat
REM Windows
install.bat INSTALL GEN C:\Projects\GENFrameWork
install.bat UPDATE GEN C:\Projects\GENFrameWork
install.bat INSTALL ANDROID_NDK-SDK C:\Projects\GENFrameWork
install.bat INSTALL ESP_IDF_TOOLCHAIN C:\Projects\GENFrameWork
install.bat INSTALL STM32 C:\Projects\GENFrameWork
install.bat INSTALL ESP32 C:\Projects\GENFrameWork
install.bat COMPILE EXAMPLES C:\Projects\GENFrameWork
```

```bash
# Linux / WSL
./install.bash INSTALL GEN /home/[user]/Projects/genframework
./install.bash UPDATE GEN /home/[user]/Projects/genframework
./install.bash INSTALL ANDROID_NDK-SDK /home/[user]/Projects/genframework
./install.bash INSTALL ESP_IDF_TOOLCHAIN /home/[user]/Projects/genframework
./install.bash INSTALL STM32 /home/[user]/Projects/genframework
./install.bash INSTALL ESP32 /home/[user]/Projects/genframework
./install.bash COMPILE EXAMPLES /home/[user]/Projects/genframework
```
