#!/usr/bin/env python3
"""Download microcontroller libraries for GEN Framework.

Installs STM32Cube HAL1 packages into ThirdPartyLibraries/STM32 and the
ESP-IDF release into ThirdPartyLibraries/esp-idf. The GEN installer calls
the host wrapper (microcontroler.bat or microcontroler.bash). Packages
already present and valid are left unchanged.

Commands are INSTALL, UPDATE and CHECK. The selector is STM32, ESP32, or
one STM32 series such as STM32_F0. STM32 selects every supported STM32
package. INSTALL GEN, with no other selector, installs ESP32, STM32_F0,
STM32_F4 and STM32_WB.

STM32: clones the official ST repository and initializes the HAL, CMSIS
device and USB device library submodules. Other BSP and middleware
submodules stay uninitialized.

ESP-IDF: downloads the pinned release zip, which includes the submodules,
and stores the sources the way ThirdPartyLibraries already vendors them:
submodule contents in place, git metadata and upstream .gitignore files
omitted, version.txt recording the release. Host compilers stay with
INSTALL ESP_IDF_TOOLCHAIN.
"""

from __future__ import annotations

import hashlib
import os
import re
import shutil
import stat
import subprocess
import sys
import urllib.error
import urllib.request
import zipfile
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
CONFIG_FILE = SCRIPT_DIR / "microcontroler.cfg"
GEN_ROOT = SCRIPT_DIR.parents[2]
THIRDPARTY = GEN_ROOT / "ThirdPartyLibraries"
THIRDPARTY_STM32 = THIRDPARTY / "STM32"
COMMANDS = ("INSTALL", "UPDATE", "CHECK")
STM32_GITHUB_ORG = "https://github.com/STMicroelectronics"
ESP_IDF_GIT_URL = "https://github.com/espressif/esp-idf.git"


def fail(message: str) -> None:
    print(f"[GEN MCU] ERROR: {message}", file=sys.stderr)
    raise SystemExit(1)


def load_config() -> tuple[list[dict[str, str]], dict[str, str]]:
    if not CONFIG_FILE.is_file():
        fail(f"Configuration file not found: {CONFIG_FILE}")

    stm32: list[dict[str, str]] = []
    esp32: dict[str, str] | None = None
    for raw in CONFIG_FILE.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        parts = line.split("|")
        kind = parts[0]
        if kind == "STM32":
            if len(parts) != 7:
                fail(f"Invalid STM32 configuration line: {raw}")
            stm32.append(
                {
                    "name": parts[1],
                    "series": parts[2],
                    "hal_dir": parts[3],
                    "device_dir": parts[4],
                    "hal_header": parts[5],
                    "device_header": parts[6],
                }
            )
        elif kind == "ESP32":
            if len(parts) != 6:
                fail(f"Invalid ESP32 configuration line: {raw}")
            esp32 = {
                "name": parts[1],
                "version": parts[2],
                "url": parts[3],
                "mirror": parts[4],
                "sha256": parts[5].lower(),
            }
        else:
            fail(f"Invalid configuration line: {raw}")
    if not stm32:
        fail(f"No STM32 HAL1 packages listed in {CONFIG_FILE}")
    if esp32 is None:
        fail(f"No ESP32 library listed in {CONFIG_FILE}")
    return stm32, esp32


def package_root(package: dict[str, str]) -> Path:
    return THIRDPARTY_STM32 / package["name"]


USB_DEVICE_SUBMODULE = "Middlewares/ST/STM32_USB_Device_Library"
USB_DEVICE_MARKER = Path("Middlewares/ST/STM32_USB_Device_Library/Core/Src/usbd_core.c")


def required_files(package: dict[str, str]) -> list[Path]:
    root = package_root(package)
    files = [
        root / "Drivers" / package["hal_dir"] / "Inc" / package["hal_header"],
        root / "Drivers" / "CMSIS" / "Include" / "cmsis_gcc.h",
        root / "Drivers" / "CMSIS" / "Device" / "ST" / package["device_dir"] / "Include" / package["device_header"],
    ]
    if USB_DEVICE_SUBMODULE in gitmodules_paths(root):
        files.append(root / USB_DEVICE_MARKER)
    return files


def package_is_valid(package: dict[str, str]) -> bool:
    return all(path.is_file() for path in required_files(package))


def run_git(args: list[str], cwd: Path | None = None) -> None:
    command = ["git", "-c", "core.longpaths=true", *args]
    result = subprocess.run(command, cwd=str(cwd) if cwd else None)
    if result.returncode != 0:
        fail(f"git {' '.join(args)} failed with exit code {result.returncode}")


def gitmodules_paths(root: Path) -> set[str]:
    gitmodules = root / ".gitmodules"
    if not gitmodules.is_file():
        return set()
    paths: set[str] = set()
    for raw in gitmodules.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw.strip()
        if line.startswith("path"):
            _, _, value = line.partition("=")
            paths.add(value.strip().replace("\\", "/"))
    return paths


def ensure_component(root: Path, relative: str, marker: Path) -> None:
    if marker.is_file():
        return
    if relative not in gitmodules_paths(root):
        fail(f"{root.name}: missing {marker.relative_to(root)} and it is not a submodule")
    print(f"[GEN MCU] Initializing {root.name} submodule {relative}")
    run_git(["submodule", "update", "--init", "--depth", "1", "--", relative], cwd=root)
    if not marker.is_file():
        fail(f"{root.name}: {marker.relative_to(root)} is still missing after submodule update")


def validate_stm32_package(package: dict[str, str]) -> None:
    missing = [path for path in required_files(package) if not path.is_file()]
    if missing:
        fail(f"{package['name']} is incomplete: {missing[0]}")
    print(f"[GEN MCU] {package['name']} validation OK ({package['series']})")


def initialize_stm32_components(package: dict[str, str]) -> None:
    root = package_root(package)
    hal_marker = root / "Drivers" / package["hal_dir"] / "Inc" / package["hal_header"]
    device_marker = (
        root / "Drivers" / "CMSIS" / "Device" / "ST" / package["device_dir"] / "Include" / package["device_header"]
    )
    ensure_component(root, f"Drivers/{package['hal_dir']}", hal_marker)
    ensure_component(
        root,
        f"Drivers/CMSIS/Device/ST/{package['device_dir']}",
        device_marker,
    )
    if USB_DEVICE_SUBMODULE in gitmodules_paths(root):
        ensure_component(root, USB_DEVICE_SUBMODULE, root / USB_DEVICE_MARKER)


def install_stm32_package(package: dict[str, str], *, force: bool, check_only: bool) -> None:
    root = package_root(package)
    if package_is_valid(package) and not force:
        print(f"[GEN MCU] {package['name']} already installed.")
        validate_stm32_package(package)
        return

    if check_only:
        fail(f"{package['name']} is not installed. Run INSTALL to download it.")

    if shutil.which("git") is None:
        fail("Git is required to download STM32Cube packages.")

    if root.exists() and not force and any(root.iterdir()):
        initialize_stm32_components(package)
        if package_is_valid(package):
            print(f"[GEN MCU] {package['name']} submodules completed.")
            validate_stm32_package(package)
            return
        fail(f"{root} exists but is incomplete. Run UPDATE to replace it.")

    if root.exists():
        print(f"[GEN MCU] Replacing {root}")
        remove_tree(root)

    THIRDPARTY_STM32.mkdir(parents=True, exist_ok=True)
    url = f"{STM32_GITHUB_ORG}/{package['name']}.git"
    print(f"[GEN MCU] Cloning {url}")
    run_git(["clone", "--depth", "1", url, str(root)])
    initialize_stm32_components(package)
    validate_stm32_package(package)


def esp_idf_root(package: dict[str, str]) -> Path:
    return THIRDPARTY / package["name"]


def esp_idf_submodules(idf_path: Path) -> list[Path]:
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


def esp_idf_is_valid(package: dict[str, str]) -> bool:
    root = esp_idf_root(package)
    version_file = root / "version.txt"
    if not version_file.is_file():
        return False
    if version_file.read_text(encoding="utf-8").strip() != package["version"]:
        return False
    if not (root / "tools" / "idf_tools.py").is_file():
        return False
    if not (root / "tools" / "cmake" / "idf.cmake").is_file():
        return False
    submodules = esp_idf_submodules(root)
    if not submodules:
        return False
    return all(folder.is_dir() and any(folder.iterdir()) for folder in submodules)


def validate_esp_idf(package: dict[str, str]) -> None:
    root = esp_idf_root(package)
    if not esp_idf_is_valid(package):
        fail(f"{package['name']} {package['version']} is incomplete under {root}")
    print(f"[GEN MCU] {package['name']} validation OK ({package['version']})")


def remove_tree(root: Path) -> None:
    def retry(func, path, _exc) -> None:
        os.chmod(path, stat.S_IWRITE)
        func(path)

    shutil.rmtree(root, onerror=retry)


def strip_vendor_metadata(root: Path) -> None:
    for dirpath, dirnames, filenames in os.walk(root, topdown=False):
        current = Path(dirpath)
        for name in dirnames:
            if name == ".git":
                remove_tree(current / name)
        for name in filenames:
            if name in {".git", ".gitignore"}:
                path = current / name
                try:
                    path.unlink()
                except OSError:
                    os.chmod(path, stat.S_IWRITE)
                    path.unlink()


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def download_file(url: str, destination: Path) -> None:
    print(f"[GEN MCU] Downloading {url}")
    request = urllib.request.Request(url, headers={"User-Agent": "GEN-Framework-installer"})
    with urllib.request.urlopen(request) as response, destination.open("wb") as handle:
        shutil.copyfileobj(response, handle)


def find_esp_idf_root(extract_dir: Path) -> Path:
    if (extract_dir / "tools" / "idf_tools.py").is_file():
        return extract_dir
    matches = [
        path
        for path in extract_dir.iterdir()
        if path.is_dir() and (path / "tools" / "idf_tools.py").is_file()
    ]
    if len(matches) != 1:
        fail(f"ESP-IDF release archive did not contain tools/idf_tools.py under {extract_dir}")
    return matches[0]


def install_esp_idf_from_zip(package: dict[str, str], staging: Path) -> None:
    archive = staging / f"{package['name']}-{package['version']}.zip"
    try:
        download_file(package["url"], archive)
    except (urllib.error.URLError, OSError) as exc:
        print(f"[GEN MCU] Primary download failed: {exc}")
        try:
            download_file(package["mirror"], archive)
        except (urllib.error.URLError, OSError) as mirror_exc:
            fail(f"download failed: {package['mirror']}: {mirror_exc}")

    digest = sha256_file(archive)
    if digest != package["sha256"]:
        fail(f"{archive.name} SHA-256 mismatch: {digest}")

    extract_dir = staging / "extract"
    extract_dir.mkdir(parents=True, exist_ok=True)
    print(f"[GEN MCU] Extracting {archive.name}")
    with zipfile.ZipFile(archive) as zipped:
        zipped.extractall(extract_dir)

    source = find_esp_idf_root(extract_dir)
    destination = esp_idf_root(package)
    if destination.exists():
        remove_tree(destination)
    shutil.move(str(source), str(destination))
    strip_vendor_metadata(destination)
    (destination / "version.txt").write_text(package["version"] + "\n", encoding="utf-8")


def install_esp_idf_from_git(package: dict[str, str]) -> None:
    if shutil.which("git") is None:
        fail("Git is required to clone ESP-IDF after the release zip could not be used.")
    destination = esp_idf_root(package)
    if destination.exists():
        remove_tree(destination)
    print(f"[GEN MCU] Cloning {ESP_IDF_GIT_URL} {package['version']}")
    run_git(
        [
            "clone",
            "--branch",
            package["version"],
            "--depth",
            "1",
            "--recursive",
            ESP_IDF_GIT_URL,
            str(destination),
        ]
    )
    strip_vendor_metadata(destination)
    (destination / "version.txt").write_text(package["version"] + "\n", encoding="utf-8")


def install_esp_idf(package: dict[str, str], *, force: bool, check_only: bool) -> None:
    root = esp_idf_root(package)
    if esp_idf_is_valid(package) and not force:
        print(f"[GEN MCU] {package['name']} already installed.")
        validate_esp_idf(package)
        return

    if check_only:
        fail(f"{package['name']} is not installed. Run INSTALL to download it.")

    if root.exists() and not force and any(root.iterdir()):
        fail(f"{root} exists but is incomplete. Run UPDATE to replace it.")

    staging = THIRDPARTY / f".gen-mcu-install-{os.getpid()}"
    if staging.exists():
        remove_tree(staging)
    staging.mkdir(parents=True, exist_ok=True)
    try:
        try:
            install_esp_idf_from_zip(package, staging)
        except SystemExit:
            print("[GEN MCU] Release zip install failed, cloning the ESP-IDF tag instead")
            install_esp_idf_from_git(package)
    finally:
        if staging.exists():
            remove_tree(staging)

    validate_esp_idf(package)


def series_key(series: str) -> str:
    text = series.strip().upper()
    if text.startswith("STM32"):
        text = text[len("STM32") :]
    return text


def selector_name(package: dict[str, str]) -> str:
    return f"STM32_{series_key(package['series'])}"


def supported_selectors(stm32_packages: list[dict[str, str]]) -> list[str]:
    return ["STM32", "ESP32", *[selector_name(package) for package in stm32_packages]]


def print_help(stm32_packages: list[dict[str, str]] | None = None) -> None:
    script = "microcontroler.bat" if os.name == "nt" else "microcontroler.bash"
    selectors = "STM32, ESP32, STM32_<serie>"
    if stm32_packages:
        selectors = ", ".join(supported_selectors(stm32_packages))
    print(
        f"""
Instalador MicroControler

Uso:
  {script} <COMMAND> <SELECTOR> <absolute_path>

Comandos:
  INSTALL   Instala el selector. Un paquete presente y valido se deja como esta.
  UPDATE    Sustituye los paquetes del selector y los vuelve a instalar.
  CHECK     Valida el selector. No descarga.

Selectores:
  STM32       Todos los paquetes STM32 HAL1 soportados.
  ESP32       La libreria esp-idf.
  STM32_F0    Un paquete STM32. La misma forma vale para cada serie HAL1.

Selectores admitidos:
  {selectors}

Las series HAL2 no se instalan.
INSTALL GEN, sin otro selector, instala ESP32, STM32_F0, STM32_F4 y STM32_WB.

Ejemplos:
  {script} INSTALL STM32 <absolute_path>
  {script} INSTALL STM32_F0 <absolute_path>
  {script} INSTALL ESP32 <absolute_path>
  {script} CHECK STM32 <absolute_path>
  {script} UPDATE STM32_F0 <absolute_path>
""".strip()
    )


def resolve_absolute_path(raw: str) -> Path:
    path = Path(raw).expanduser()
    if not path.is_absolute():
        fail(f"path must be absolute: {raw}")
    return path.resolve()


def select_packages(
    selector: str,
    stm32_packages: list[dict[str, str]],
    esp32_package: dict[str, str],
) -> tuple[list[dict[str, str]], dict[str, str] | None]:
    if selector == "STM32":
        return list(stm32_packages), None
    if selector == "ESP32":
        return [], esp32_package
    if selector.startswith("STM32_"):
        wanted = selector[len("STM32_") :]
        for package in stm32_packages:
            if series_key(package["series"]) == wanted:
                return [package], None
        fail(
            f"Unknown STM32 selector '{selector}'. "
            "HAL2 series are not installed by this script."
        )
    fail(
        f"Unknown selector '{selector}'. "
        "Use STM32, ESP32, or one STM32 series such as STM32_F0."
    )
    raise AssertionError("unreachable")


def set_gen_root(root: Path) -> None:
    global GEN_ROOT, THIRDPARTY, THIRDPARTY_STM32
    GEN_ROOT = root
    THIRDPARTY = GEN_ROOT / "ThirdPartyLibraries"
    THIRDPARTY_STM32 = THIRDPARTY / "STM32"


def main(argv: list[str]) -> int:
    if len(argv) == 0 or argv[0] in {"-h", "--help", "HELP"}:
        try:
            stm32_packages, _esp32 = load_config()
        except SystemExit:
            stm32_packages = None
        print_help(stm32_packages)
        return 0

    if len(argv) != 3:
        fail("usage: INSTALL|UPDATE|CHECK <SELECTOR> <absolute_path>")

    command = argv[0]
    selector = argv[1]
    if command != command.upper() or command not in COMMANDS:
        fail("Commands must be uppercase: INSTALL, UPDATE or CHECK.")
    if selector != selector.upper():
        fail(f"Selector must be uppercase: {selector}")

    set_gen_root(resolve_absolute_path(argv[2]))
    if not THIRDPARTY.is_dir():
        fail(f"ThirdPartyLibraries not found under {GEN_ROOT}")

    stm32_packages, esp32_package = load_config()
    selected_stm32, selected_esp32 = select_packages(selector, stm32_packages, esp32_package)

    print(f"[GEN MCU] {command} {selector}")
    print(f"[GEN MCU] ThirdPartyLibraries root: {THIRDPARTY}")
    names = [package["name"] for package in selected_stm32]
    if selected_esp32 is not None:
        names.append(selected_esp32["name"])
    print(f"[GEN MCU] Packages: {', '.join(names)}")

    force = command == "UPDATE"
    check_only = command == "CHECK"
    for package in selected_stm32:
        install_stm32_package(package, force=force, check_only=check_only)
    if selected_esp32 is not None:
        install_esp_idf(selected_esp32, force=force, check_only=check_only)

    print("[GEN MCU] Microcontroller libraries are ready for GEN Framework.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
