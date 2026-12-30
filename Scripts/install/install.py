#!/usr/bin/env python3
"""GEN Framework installer — INSTALL / UPDATE / CHECK commands (GitLab HTTPS)."""

from __future__ import annotations

import os
import re
import shutil
import stat
import subprocess
import sys
from pathlib import Path

GITLAB_GROUP = "https://gitlab.genframework.com/gen_framework"
BRANCH = "develop"

# Local folder names (PascalCase). GitLab project slugs are lowercase.
REPOS = (
    "Common",
    "GEN",
    "ThirdPartyLibraries",
    "Examples",
    "Resources",
    "Tests",
    "Utilities",
    "Documents",
)

GEN_REPO_URL = f"{GITLAB_GROUP}/gen.git"
ANDROID_TARGET = "ANDROID_NDK-SDK"
ANDROID_SCRIPT_REL = Path("Common") / "Scripts" / "android_ndk-sdk"
ARM_GNU_TARGET = "ARM_GNU_TOOLCHAIN"
ESP_IDF_TARGET = "ESP_IDF_TOOLCHAIN"
MICROCONTROLER_SCRIPT_REL = Path("Common") / "Scripts" / "MicroControler"
GEN_DEFAULT_MICROCONTROLLERS = (
    "ESP32",
    "STM32_F0",
    "STM32_F4",
    "STM32_WB",
)
MICROCONTROLER_SELECTORS = (
    "STM32",
    "ESP32",
    "STM32_C0",
    "STM32_F0",
    "STM32_F1",
    "STM32_F2",
    "STM32_F3",
    "STM32_F4",
    "STM32_F7",
    "STM32_G0",
    "STM32_G4",
    "STM32_H5",
    "STM32_H7",
    "STM32_H7RS",
    "STM32_L0",
    "STM32_L1",
    "STM32_L4",
    "STM32_L5",
    "STM32_N6",
    "STM32_U0",
    "STM32_U3",
    "STM32_U5",
    "STM32_WB",
    "STM32_WB0",
    "STM32_WBA",
    "STM32_WL",
    "STM32_WL3",
)
ESP_IDF_REL = Path("ThirdPartyLibraries") / "esp-idf"
ESP_IDF_TOOLS_REL = Path("tools") / "idf_tools.py"
ESP_IDF_VERSION_REL = Path("tools") / "cmake" / "version.cmake"
ESP_IDF_COMPILERS = (
    "xtensa-esp-elf-gcc",
    "riscv32-esp-elf-gcc",
)
COMPILE_SCRIPT_REL = Path("Common") / "Scripts" / "compile"
LISTAPP_NAME = "listapp.txt"

# COMPILE target -> path segment in listapp relative paths (None = all apps).
# App names are never hardcoded: each COMPILE run re-reads listapp.txt from
# the destination tree via that tree's compile loader.
COMPILE_TARGETS: dict[str, str | None] = {
    "EXAMPLES": "Examples",
    "TESTS": "Tests",
    "UTILITIES": "Utilities",
    "ALL": None,
}


def print_help() -> None:
    script = "install.bat" if os.name == "nt" else "install.bash"
    print(
        f"""
GEN Framework installer

Usage:
  {script} <COMMAND> <TARGET> <absolute_path>

Commands (uppercase):
  INSTALL GEN <absolute_path>
      Create <absolute_path> if needed, clone develop of all gen_framework
      repositories over HTTPS from GitLab, ensure user write permissions on
      the whole tree, then install the host Android SDK/NDK into
      ThirdPartyLibraries (non-interactive licenses), then install the
      default microcontroller libraries: ESP32, STM32_F0, STM32_F4 and
      STM32_WB.

  INSTALL GEN_NOTANDROID <absolute_path>
      Same as INSTALL GEN but skips the Android SDK/NDK step. The default
      microcontroller libraries are still installed.

  UPDATE GEN <absolute_path>
      Require that <absolute_path> already exists, then git pull develop on
      each repository and re-apply user write permissions on the tree.

  INSTALL ANDROID_NDK-SDK <absolute_path>
      Install the Android SDK/NDK for the current host OS (Windows or Linux)
      into <absolute_path>/ThirdPartyLibraries. Requires that ThirdPartyLibraries
      already exists. Uses Common/Scripts/android_ndk-sdk from that tree.
      Licenses are accepted automatically (non-interactive). If no suitable
      JDK 17+ is found, Microsoft OpenJDK 17 is installed under
      ThirdPartyLibraries/jdk.

  INSTALL ARM_GNU_TOOLCHAIN <absolute_path>
      Install the host Arm GNU Toolchain (arm-none-eabi) used by TARGET=STM32.
      The current host decides the compiler: Windows uses winget
      Arm.GnuArmEmbeddedToolchain; Linux / WSL uses apt gcc-arm-none-eabi.
      STM32 output stays in CMake/Build/Microprocessors/STM32. If you later
      compile STM32 from the other host, delete that build directory first.
      The compiler stays on the host, like clang-cl / gcc; it is not copied
      into ThirdPartyLibraries. The absolute_path is the GEN tree, used only
      to confirm the framework install.

  INSTALL ESP_IDF_TOOLCHAIN <absolute_path>
      Install the host ESP-IDF tools used by TARGET=ESP32: the Xtensa and
      RISC-V cross compilers and the ESP-IDF Python environment. If
      <absolute_path>/ThirdPartyLibraries/esp-idf is missing, the
      microcontroller library installer downloads that release first. The
      tools stay on the host under IDF_TOOLS_PATH (default ~/.espressif);
      they are not copied into ThirdPartyLibraries. ESP32 output stays in
      CMake/Build/Microprocessors/ESP32. Load the tools for a shell session
      with the export script of that ESP-IDF release.

  INSTALL|UPDATE|CHECK STM32|ESP32|STM32_<series> <absolute_path>
      Install, refresh or validate microcontroller libraries in
      <absolute_path>/ThirdPartyLibraries. STM32 selects every supported
      STM32 HAL1 package. ESP32 selects esp-idf. STM32_F0 and the other
      STM32_<series> selectors choose one HAL1 package. Uses
      Common/Scripts/MicroControler from that tree. HAL2 packages are not
      installed. INSTALL GEN, with no other selector, installs ESP32,
      STM32_F0, STM32_F4 and STM32_WB.

  COMPILE EXAMPLES|TESTS|UTILITIES|ALL <absolute_path>
      Compile selected applications from listapp.txt via Common/Scripts/compile
      (compile.bat / compile.bash). On Linux, compile is invoked with DOCKER.
      Android is included automatically when the matching SDK/NDK is installed.
      STM32 and ESP32 are included automatically when the default
      microcontroller libraries are present. On Linux, STM32 uses the Docker
      image and ESP32 compiles on the host with the ESP-IDF tools.
      EXAMPLES / TESTS / UTILITIES filter by repo folder; ALL compiles every
      entry in listapp.txt.

Examples:
  Windows:  install.bat INSTALL GEN C:/GENFrameWork
            install.bat INSTALL GEN_NOTANDROID C:/GENFrameWork
            install.bat UPDATE GEN C:/GENFrameWork
            install.bat INSTALL ANDROID_NDK-SDK C:/GENFrameWork
            install.bat INSTALL ARM_GNU_TOOLCHAIN C:/GENFrameWork
            install.bat INSTALL ESP_IDF_TOOLCHAIN C:/GENFrameWork
            install.bat INSTALL STM32 C:/GENFrameWork
            install.bat INSTALL STM32_F0 C:/GENFrameWork
            install.bat INSTALL ESP32 C:/GENFrameWork
            install.bat CHECK STM32 C:/GENFrameWork
            install.bat COMPILE EXAMPLES C:/GENFrameWork
            install.bat COMPILE TESTS C:/GENFrameWork
            install.bat COMPILE UTILITIES C:/GENFrameWork
            install.bat COMPILE ALL C:/GENFrameWork
  Linux:    install.bash INSTALL GEN /home/[user]/genframework
            install.bash INSTALL GEN_NOTANDROID /home/[user]/genframework
            install.bash UPDATE GEN /home/[user]/genframework
            install.bash INSTALL ANDROID_NDK-SDK /home/[user]/genframework
            install.bash INSTALL ARM_GNU_TOOLCHAIN /home/[user]/genframework
            install.bash INSTALL ESP_IDF_TOOLCHAIN /home/[user]/genframework
            install.bash INSTALL STM32 /home/[user]/genframework
            install.bash INSTALL STM32_F0 /home/[user]/genframework
            install.bash INSTALL ESP32 /home/[user]/genframework
            install.bash CHECK STM32 /home/[user]/genframework
            install.bash COMPILE EXAMPLES /home/[user]/genframework
            install.bash COMPILE ALL /home/[user]/genframework

Repositories ({BRANCH} via HTTPS):
  {", ".join(REPOS)}

Source: {GITLAB_GROUP}
""".strip()
    )


def fail(message: str, code: int = 1) -> None:
    print(f"ERROR: {message}", file=sys.stderr)
    raise SystemExit(code)


def require_git() -> None:
    if shutil.which("git") is None:
        fail("git is not available in PATH. Install Git and retry.")


def run_git(args: list[str], *, cwd: Path | None = None) -> subprocess.CompletedProcess[str]:
    # Windows MAX_PATH breaks checkout of some Tests assets unless long paths are enabled.
    if os.name == "nt":
        cmd = ["git", "-c", "core.longpaths=true", *args]
    else:
        cmd = ["git", *args]
    print(f"  > {' '.join(cmd)}")
    result = subprocess.run(
        cmd,
        cwd=str(cwd) if cwd else None,
        text=True,
        capture_output=True,
    )
    if result.stdout.strip():
        print(result.stdout.rstrip())
    if result.returncode != 0:
        err = (result.stderr or result.stdout or "").strip()
        fail(f"git {' '.join(args)} failed" + (f":\n{err}" if err else "."))
    elif result.stderr.strip():
        # git often writes progress to stderr even on success
        print(result.stderr.rstrip())
    return result


def version_sort_key(tag: str) -> tuple:
    """Numeric key from tag name (handles Version_0.30_0_..., Version.0.26.0_...)."""
    nums = [int(n) for n in re.findall(r"\d+", tag)]
    return tuple(nums) if nums else (0,)


def format_version_label(tag: str) -> str:
    """Display tag without Version/Vertion prefix; underscores become spaces."""
    label = re.sub(r"(?i)^ver(?:s|t)ion[._]*", "", tag)
    return label.replace("_", " ").strip()


def fetch_latest_gen_tag() -> str | None:
    """Return the latest GEN tag on the remote, or None if none / unreachable.

    Silent on success; prints a warning only when the query fails.
    """
    cmd = ["git", "ls-remote", "--tags", "--refs", GEN_REPO_URL]
    result = subprocess.run(cmd, text=True, capture_output=True)
    if result.returncode != 0:
        err = (result.stderr or "").strip()
        print(f"WARNING: could not list GEN tags ({err or 'unknown error'}).")
        print(f"  > {' '.join(cmd)}")
        return None

    tags: list[str] = []
    for line in result.stdout.splitlines():
        line = line.strip()
        if not line:
            continue
        # <sha>\trefs/tags/<name>
        parts = line.split()
        if len(parts) < 2:
            continue
        ref = parts[-1]
        prefix = "refs/tags/"
        if ref.startswith(prefix):
            tags.append(ref[len(prefix) :])

    if not tags:
        return None
    return max(tags, key=version_sort_key)


def print_gen_operation_header(operation: str, root: Path) -> None:
    """Blank line, version + operation lines, blank line."""
    tag = fetch_latest_gen_tag()
    label = format_version_label(tag) if tag else "(no tags on remote)"
    print()
    print(f"Latest GEN version available: {label}")
    print(f"{operation} -> {root}")
    print()


def resolve_absolute_path(raw: str) -> Path:
    path = Path(raw).expanduser()
    if not path.is_absolute():
        fail(f"path must be absolute: {raw}")
    return path.resolve()


def repo_url(name: str) -> str:
    return f"{GITLAB_GROUP}/{name.lower()}.git"


def ensure_tree_writable(root: Path) -> None:
    """Add user write permission on every file and directory under root.

    Also keeps user-execute on directories so the tree stays traversable.
    On Windows this clears the read-only attribute via os.chmod.
    """
    print(f"Ensuring write permissions under {root} ...")
    if not root.exists():
        return

    updated = 0
    for dirpath, dirnames, filenames in os.walk(root):
        paths = [Path(dirpath)]
        paths.extend(Path(dirpath) / name for name in dirnames)
        paths.extend(Path(dirpath) / name for name in filenames)
        for path in paths:
            try:
                mode = path.stat().st_mode
                new_mode = mode | stat.S_IWUSR
                if stat.S_ISDIR(mode):
                    new_mode |= stat.S_IXUSR
                if new_mode != mode:
                    os.chmod(path, new_mode)
                    updated += 1
            except OSError as exc:
                print(f"WARNING: could not set write permission on {path}: {exc}")

    print(f"Write permissions ensured ({updated} paths updated).")


def install_gen(root: Path, *, install_android: bool = True) -> None:
    operation = "INSTALL GEN" if install_android else "INSTALL GEN_NOTANDROID"
    print_gen_operation_header(operation, root)
    root.mkdir(parents=True, exist_ok=True)

    for name in REPOS:
        dest = root / name
        if dest.exists():
            fail(
                f"'{dest}' already exists. Remove it or use UPDATE GEN on an "
                "existing framework tree."
            )
        print(f"Cloning {name} ({BRANCH})...")
        run_git(
            [
                "clone",
                "--branch",
                BRANCH,
                "--single-branch",
                repo_url(name),
                str(dest),
            ]
        )
        print()

    print(f"{operation} clone completed: {root}")
    ensure_tree_writable(root)
    if install_android:
        install_android_ndk_sdk(root)
    install_gen_default_microcontrollers(root)
    if install_android:
        print(f"{operation} completed (repos + Android NDK/SDK + default microcontrollers): {root}")
    else:
        print(f"{operation} completed (repos + default microcontrollers, no Android NDK/SDK): {root}")


def update_gen(root: Path) -> None:
    if not root.exists():
        fail(f"directory does not exist (cannot UPDATE): {root}")
    if not root.is_dir():
        fail(f"not a directory: {root}")

    print_gen_operation_header("UPDATE GEN", root)

    for name in REPOS:
        dest = root / name
        if not dest.is_dir():
            fail(f"missing repository folder: {dest}")
        if not (dest / ".git").exists():
            fail(f"not a git repository: {dest}")

        print(f"Updating {name} ({BRANCH})...")
        run_git(["fetch", "origin"], cwd=dest)
        run_git(["checkout", BRANCH], cwd=dest)
        run_git(["pull", "origin", BRANCH], cwd=dest)
        print()

    ensure_tree_writable(root)
    print(f"UPDATE GEN completed: {root}")


def android_installer_script(root: Path) -> Path:
    folder = root / ANDROID_SCRIPT_REL
    if os.name == "nt":
        return folder / "InstallAndroidNDK-SDK.bat"
    return folder / "InstallAndroidNDK-SDK.bash"


def install_android_ndk_sdk(root: Path) -> None:
    third_party = root / "ThirdPartyLibraries"
    if not third_party.is_dir():
        fail(
            f"ThirdPartyLibraries not found under '{root}'. "
            "Run INSTALL GEN first (or pass a framework tree that already has it)."
        )

    script = android_installer_script(root)
    if not script.is_file():
        fail(
            f"Android installer script not found: {script}. "
            "Ensure Common/Scripts/android_ndk-sdk is present in that tree."
        )

    host = "Windows" if os.name == "nt" else "Linux"
    print()
    print(f"INSTALL ANDROID_NDK-SDK ({host}) -> {third_party}")
    print(f"  using {script}")
    print("  licenses: auto-accept (non-interactive)")
    print()

    env = os.environ.copy()
    env["GEN_ANDROID_ACCEPT_LICENSES"] = "1"

    if os.name == "nt":
        cmd = ["cmd", "/c", str(script)]
    else:
        cmd = ["bash", str(script)]

    result = subprocess.run(cmd, cwd=str(script.parent), env=env)
    if result.returncode != 0:
        fail(f"Android NDK/SDK installer failed with exit code {result.returncode}.")

    print()
    print(f"INSTALL ANDROID_NDK-SDK completed: {third_party}")


def windows_arm_none_eabi_candidates() -> list[Path]:
    roots = [
        Path(r"C:\Program Files\Arm\GNU Toolchain mingw-w64-x86_64-arm-none-eabi"),
        Path(r"C:\Program Files (x86)\Arm\GNU Toolchain mingw-w64-x86_64-arm-none-eabi"),
        Path(r"C:\Program Files\Arm GNU Toolchain arm-none-eabi"),
        Path(r"C:\Program Files (x86)\Arm GNU Toolchain arm-none-eabi"),
    ]
    found: list[Path] = []
    for root in roots:
        if not root.is_dir():
            continue
        found.extend(sorted(root.glob("*/bin/arm-none-eabi-gcc.exe")))
    return found


def host_arm_none_eabi_compiler() -> str | None:
    found = shutil.which("arm-none-eabi-gcc")
    if found:
        return found
    if os.name == "nt":
        candidates = windows_arm_none_eabi_candidates()
        if candidates:
            return str(candidates[-1])
    return None


def ensure_windows_user_path(bin_dir: Path) -> None:
    current = os.environ.get("PATH", "")
    bin_text = str(bin_dir)
    if bin_text.lower() not in current.lower():
        os.environ["PATH"] = bin_text + os.pathsep + current
    user_path = ""
    try:
        import winreg

        with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Environment", 0, winreg.KEY_READ) as key:
            user_path, _ = winreg.QueryValueEx(key, "Path")
    except OSError:
        user_path = ""
    parts = [part for part in user_path.split(";") if part]
    if any(part.lower() == bin_text.lower() for part in parts):
        return
    new_user_path = ";".join([*parts, bin_text]) if parts else bin_text
    subprocess.run(["setx", "Path", new_user_path], check=False)


def microcontroler_installer_script(root: Path) -> Path:
    folder = root / MICROCONTROLER_SCRIPT_REL
    if os.name == "nt":
        return folder / "microcontroler.bat"
    return folder / "microcontroler.bash"


def is_microcontroler_selector(target: str) -> bool:
    return target in MICROCONTROLER_SELECTORS


def install_gen_default_microcontrollers(root: Path) -> None:
    print()
    print("INSTALL GEN default microcontrollers: " + ", ".join(GEN_DEFAULT_MICROCONTROLLERS))
    for selector in GEN_DEFAULT_MICROCONTROLLERS:
        run_microcontroler(root, "INSTALL", selector)


def run_microcontroler(root: Path, command: str, selector: str) -> None:
    third_party = root / "ThirdPartyLibraries"
    if not third_party.is_dir():
        fail(
            f"ThirdPartyLibraries not found under '{root}'. "
            "Run INSTALL GEN first (or pass a framework tree that already has it)."
        )

    script = microcontroler_installer_script(root)
    if not script.is_file():
        fail(
            f"MicroControler installer script not found: {script}. "
            "Ensure Common/Scripts/MicroControler is present in that tree."
        )

    host = "Windows" if os.name == "nt" else "Linux"
    print()
    print(f"{command} {selector} ({host}) -> {third_party}", flush=True)
    print(f"  using {script}", flush=True)
    print()

    script_args = [command, selector, str(root)]
    if os.name == "nt":
        cmd = ["cmd", "/c", str(script), *script_args]
    else:
        cmd = ["bash", str(script), *script_args]

    result = subprocess.run(cmd, cwd=str(script.parent))
    if result.returncode != 0:
        fail(f"{command} {selector} failed with exit code {result.returncode}.")

    print()
    print(f"{command} {selector} completed: {third_party}")


def install_arm_gnu_toolchain(root: Path) -> None:
    if not root.is_dir():
        fail(
            f"GEN framework path not found: '{root}'. "
            "Run INSTALL GEN first (or pass an existing framework tree)."
        )

    existing = host_arm_none_eabi_compiler()
    host = "Windows" if os.name == "nt" else "Linux"
    print()
    print(f"INSTALL ARM_GNU_TOOLCHAIN ({host}) -> host compiler")
    if existing:
        if os.name == "nt":
            ensure_windows_user_path(Path(existing).parent)
        print(f"  already installed: {existing}")
        print()
        print("INSTALL ARM_GNU_TOOLCHAIN completed: host compiler")
        return

    if os.name == "nt":
        winget = shutil.which("winget")
        if not winget:
            fail(
                "winget not found. Install GNU Arm Embedded Toolchain "
                "(Arm.GnuArmEmbeddedToolchain) or STM32CubeCLT, then put "
                "arm-none-eabi-gcc on PATH."
            )
        cmd = [
            winget,
            "install",
            "-e",
            "--id",
            "Arm.GnuArmEmbeddedToolchain",
            "--accept-package-agreements",
            "--accept-source-agreements",
        ]
        print("  using winget Arm.GnuArmEmbeddedToolchain")
    else:
        apt = shutil.which("apt-get")
        if not apt:
            fail(
                "apt-get not found. Install gcc-arm-none-eabi, "
                "libnewlib-arm-none-eabi and libstdc++-arm-none-eabi-newlib."
            )
        packages = [
            "gcc-arm-none-eabi",
            "libnewlib-arm-none-eabi",
            "libstdc++-arm-none-eabi-newlib",
            "libstdc++-arm-none-eabi-dev",
        ]
        prefix: list[str] = []
        if hasattr(os, "geteuid") and os.geteuid() != 0:
            sudo = shutil.which("sudo")
            if not sudo:
                fail("Installing gcc-arm-none-eabi requires root or sudo.")
            prefix = [sudo]
        cmd = [*prefix, apt, "install", "-y", *packages]
        print("  using apt gcc-arm-none-eabi")

    print()
    result = subprocess.run(cmd)
    if result.returncode != 0:
        fail(f"Arm GNU Toolchain host installer failed with exit code {result.returncode}.")

    compiler = host_arm_none_eabi_compiler()
    if compiler and os.name == "nt":
        ensure_windows_user_path(Path(compiler).parent)
        compiler = host_arm_none_eabi_compiler()
    print()
    if compiler:
        print(f"INSTALL ARM_GNU_TOOLCHAIN completed: {compiler}")
    else:
        print(
            "INSTALL ARM_GNU_TOOLCHAIN completed. "
            "Open a new terminal so PATH includes arm-none-eabi-gcc."
        )


def esp_idf_version(idf_path: Path) -> str:
    version_file = idf_path / ESP_IDF_VERSION_REL
    if not version_file.is_file():
        fail(f"ESP-IDF version file not found: {version_file}")
    text = version_file.read_text(encoding="utf-8")
    parts: list[str] = []
    for field in ("MAJOR", "MINOR", "PATCH"):
        match = re.search(rf"set\(IDF_VERSION_{field}\s+(\d+)\)", text)
        if match is None:
            fail(f"unable to read IDF_VERSION_{field} from {version_file}")
        parts.append(match.group(1))
    return "v" + ".".join(parts)


def esp_idf_submodules(idf_path: Path) -> list[Path]:
    """Return every submodule folder declared by .gitmodules, nested ones included."""
    gitmodules = idf_path / ".gitmodules"
    if not gitmodules.is_file():
        return []
    found: list[Path] = []
    pattern = re.compile(r"^\s*path\s*=\s*(\S+)\s*$", re.MULTILINE)
    for relative in pattern.findall(gitmodules.read_text(encoding="utf-8")):
        folder = idf_path / relative
        found.append(folder)
        found.extend(esp_idf_submodules(folder))
    return found


def check_esp_idf(idf_path: Path) -> str:
    if not idf_path.is_dir():
        fail(
            f"ESP-IDF folder not found: '{idf_path}'. "
            "Run INSTALL GEN first (or pass a framework tree that already has ThirdPartyLibraries/esp-idf)."
        )
    tools = idf_path / ESP_IDF_TOOLS_REL
    if not tools.is_file():
        fail(f"ESP-IDF tools installer not found: {tools}")

    version = esp_idf_version(idf_path)
    submodules = esp_idf_submodules(idf_path)
    if not submodules:
        fail(f"no ESP-IDF submodules declared in {idf_path / '.gitmodules'}")
    missing = [
        folder.relative_to(idf_path).as_posix()
        for folder in submodules
        if not folder.is_dir() or not any(folder.iterdir())
    ]
    if missing:
        fail(
            f"ESP-IDF {version} is incomplete. Missing submodules under {idf_path}:\n  "
            + "\n  ".join(missing)
        )
    return version


def esp_idf_environment(idf_path: Path) -> dict[str, str]:
    env = os.environ.copy()
    env["IDF_PATH"] = str(idf_path)
    # Keep the vendored tree free of bytecode caches.
    env["PYTHONDONTWRITEBYTECODE"] = "1"
    return env


def run_esp_idf_tools(idf_path: Path, env: dict[str, str], args: list[str]) -> None:
    cmd = [sys.executable, str(idf_path / ESP_IDF_TOOLS_REL), "--idf-path", str(idf_path), *args]
    print(f"  > idf_tools.py {' '.join(args)}", flush=True)
    result = subprocess.run(cmd, cwd=str(idf_path), env=env)
    if result.returncode != 0:
        fail(f"ESP-IDF tools installer failed ({' '.join(args)}) with exit code {result.returncode}.")


def export_esp_idf(idf_path: Path, env: dict[str, str]) -> dict[str, str]:
    """Return the environment prepared by idf_tools.py export."""
    cmd = [
        sys.executable,
        str(idf_path / ESP_IDF_TOOLS_REL),
        "--idf-path",
        str(idf_path),
        "export",
        "--format",
        "key-value",
    ]
    print("  > idf_tools.py export --format key-value")
    result = subprocess.run(cmd, cwd=str(idf_path), env=env, text=True, capture_output=True)
    if result.returncode != 0:
        err = (result.stderr or result.stdout or "").strip()
        fail("ESP-IDF environment export failed" + (f":\n{err}" if err else "."))

    exported = env.copy()
    for line in result.stdout.splitlines():
        key, separator, value = line.partition("=")
        if not separator or not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", key):
            continue
        if key == "PATH":
            prefix = [part for part in value.split(os.pathsep) if part and "$PATH" not in part and "%PATH%" not in part]
            exported["PATH"] = os.pathsep.join([*prefix, env.get("PATH", "")])
        else:
            exported[key] = value
    return exported


def install_esp_idf_toolchain(root: Path) -> None:
    if not root.is_dir():
        fail(
            f"GEN framework path not found: '{root}'. "
            "Run INSTALL GEN first (or pass an existing framework tree)."
        )

    idf_path = root / ESP_IDF_REL
    if not idf_path.is_dir() or not (idf_path / "tools" / "idf_tools.py").is_file():
        run_microcontroler(root, "INSTALL", "ESP32")
    version = check_esp_idf(idf_path)
    env = esp_idf_environment(idf_path)
    tools_path = Path(env.get("IDF_TOOLS_PATH") or "~/.espressif").expanduser().resolve()
    env["IDF_TOOLS_PATH"] = str(tools_path)
    # Build the Python environment for this ESP-IDF release, not a previously exported one.
    env.pop("IDF_PYTHON_ENV_PATH", None)

    host = "Windows" if os.name == "nt" else "Linux"
    print()
    print(f"INSTALL ESP_IDF_TOOLCHAIN ({host}) -> host compiler")
    print(f"  ESP-IDF {version}: {idf_path}")
    print(f"  submodules: {len(esp_idf_submodules(idf_path))} present")
    print(f"  host tools: {tools_path}")
    print()

    run_esp_idf_tools(idf_path, env, ["install"])
    print()
    run_esp_idf_tools(idf_path, env, ["install-python-env"])
    print()

    exported = export_esp_idf(idf_path, env)
    compilers: list[str] = []
    for name in ESP_IDF_COMPILERS:
        compiler = shutil.which(name, path=exported["PATH"])
        if compiler is None:
            fail(f"{name} was not found after installing the ESP-IDF tools.")
        result = subprocess.run([compiler, "--version"], env=exported, text=True, capture_output=True)
        if result.returncode != 0:
            fail(f"{compiler} failed to run with exit code {result.returncode}.")
        print(f"  {compiler}: {result.stdout.splitlines()[0]}")
        compilers.append(compiler)

    python_env = exported.get("IDF_PYTHON_ENV_PATH")
    if not python_env:
        fail("ESP-IDF Python environment was not found after installation.")
    if os.name == "nt":
        python_bin = Path(python_env) / "Scripts" / "python.exe"
    else:
        python_bin = Path(python_env) / "bin" / "python"
    sys.stdout.flush()
    check = subprocess.run(
        [str(python_bin), str(idf_path / ESP_IDF_TOOLS_REL), "--idf-path", str(idf_path), "check-python-dependencies"],
        cwd=str(idf_path),
        env=exported,
    )
    if check.returncode != 0:
        fail(f"ESP-IDF Python environment check failed with exit code {check.returncode}.")
    print(f"  Python environment: {python_env}")

    print()
    print(f"INSTALL ESP_IDF_TOOLCHAIN completed: {compilers[0]}")
    if os.name == "nt":
        print(f"  activate in a shell: {idf_path / 'export.bat'}")
    else:
        print(f"  activate in a shell: . {idf_path / 'export.sh'}")


def compile_script(root: Path) -> Path:
    folder = root / COMPILE_SCRIPT_REL
    if os.name == "nt":
        return folder / "compile.bat"
    return folder / "compile.bash"


def load_listapp_entries(compile_dir: Path, listapp_path: Path) -> list:
    """Load apps with the destination tree's compile loader (live listapp.txt)."""
    shared_path = compile_dir / "internal" / "shared.py"
    if not shared_path.is_file():
        fail(f"compile shared module not found: {shared_path}")

    import importlib.util

    spec = importlib.util.spec_from_file_location(
        "gen_install_compile_shared",
        shared_path,
    )
    if spec is None or spec.loader is None:
        fail(f"unable to load compile shared module: {shared_path}")

    module = importlib.util.module_from_spec(spec)
    # dataclasses require the module to be present in sys.modules during exec.
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module.load_listapp(listapp_path)


def apps_for_compile_target(compile_dir: Path, listapp_path: Path, target: str) -> list[str]:
    """Filter the current listapp.txt by Examples / Tests / Utilities / ALL."""
    entries = load_listapp_entries(compile_dir, listapp_path)
    if not entries:
        fail(f"no applications found in {listapp_path}")

    folder = COMPILE_TARGETS[target]
    if folder is None:
        return [entry.name for entry in entries]

    marker = f"/{folder}/"
    selected = [
        entry.name
        for entry in entries
        if marker in entry.relative_path.replace("\\", "/")
    ]
    if not selected:
        fail(f"no {target} applications found in {listapp_path}")
    return selected


def compile_apps(root: Path, target: str) -> None:
    if target not in COMPILE_TARGETS:
        fail(
            f"unknown COMPILE target '{target}'. "
            f"Use {'|'.join(COMPILE_TARGETS)}."
        )

    if not root.is_dir():
        fail(f"directory does not exist: {root}")

    compile_dir = root / COMPILE_SCRIPT_REL
    script = compile_script(root)
    listapp_path = compile_dir / LISTAPP_NAME

    if not script.is_file():
        fail(
            f"compile script not found: {script}. "
            "Ensure Common/Scripts/compile is present in that tree."
        )
    if not listapp_path.is_file():
        fail(f"listapp not found: {listapp_path}")

    # Always re-read listapp.txt from the destination tree at call time.
    app_names = apps_for_compile_target(compile_dir, listapp_path, target)
    host = "Windows" if os.name == "nt" else "Linux"
    # Linux builds go through the compile DOCKER path; Windows is native.
    compile_args = [*app_names] if os.name == "nt" else ["DOCKER", *app_names]

    print()
    print(f"COMPILE {target} ({host}) -> {root}")
    print(f"  using {script}")
    print(f"  listapp: {listapp_path}")
    print(f"  compile args: {' '.join(compile_args)}")
    print(f"  applications ({len(app_names)}): {' '.join(app_names)}")
    print()

    if os.name == "nt":
        cmd = ["cmd", "/c", str(script), *compile_args]
    else:
        cmd = ["bash", str(script), *compile_args]

    # cwd must be the compile directory so PATHLISTAPP / listapp resolve correctly.
    result = subprocess.run(cmd, cwd=str(compile_dir))
    if result.returncode != 0:
        fail(f"COMPILE {target} failed with exit code {result.returncode}.")

    print()
    print(f"COMPILE {target} completed: {root}")


def main(argv: list[str]) -> int:
    if len(argv) == 0:
        print_help()
        return 0

    command = argv[0]
    if command != command.upper():
        fail(f"unknown command '{command}'. Commands must be uppercase. Run without args for help.")

    if command in {"INSTALL", "UPDATE", "CHECK"}:
        if len(argv) != 3:
            fail(f"usage: {command} <TARGET> <absolute_path>")
        target = argv[1]
        path = resolve_absolute_path(argv[2])
        if is_microcontroler_selector(target):
            run_microcontroler(path, command, target)
            return 0
        if command == "CHECK":
            fail(
                f"unknown CHECK target '{target}'. "
                "Use STM32, ESP32, or one STM32 series such as STM32_F0."
            )
        if command == "UPDATE":
            if target != "GEN":
                fail(
                    f"unknown UPDATE target '{target}'. "
                    "Use GEN, STM32, ESP32, or one STM32 series such as STM32_F0."
                )
            require_git()
            update_gen(path)
            return 0
        if target == "GEN":
            require_git()
            install_gen(path, install_android=True)
            return 0
        if target == "GEN_NOTANDROID":
            require_git()
            install_gen(path, install_android=False)
            return 0
        if target == ANDROID_TARGET:
            install_android_ndk_sdk(path)
            return 0
        if target == ARM_GNU_TARGET:
            install_arm_gnu_toolchain(path)
            return 0
        if target == ESP_IDF_TARGET:
            require_git()
            install_esp_idf_toolchain(path)
            return 0
        fail(
            f"unknown INSTALL target '{target}'. "
            "Use GEN, GEN_NOTANDROID, ANDROID_NDK-SDK, ARM_GNU_TOOLCHAIN, "
            "ESP_IDF_TOOLCHAIN, STM32, ESP32, or one STM32 series such as STM32_F0."
        )

    if command == "COMPILE":
        if len(argv) < 3:
            fail(f"usage: COMPILE {'|'.join(COMPILE_TARGETS)} <absolute_path>")
        target = argv[1]
        path = resolve_absolute_path(argv[2])
        compile_apps(path, target)
        return 0

    fail(f"unknown command '{command}'. Run without args for help.")
    return 1


if __name__ == "__main__":
    try:
        raise SystemExit(main(sys.argv[1:]))
    except KeyboardInterrupt:
        print("\nInterrupted.", file=sys.stderr)
        raise SystemExit(130)
