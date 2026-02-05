#!/usr/bin/env python3
"""Command-line entry points for kidiff and plot_kicad_pcb."""

import sys
import os
import platform
from pathlib import Path


def setup_kicad_python_path():
    """
    Add platform-specific KiCad Python paths to sys.path.

    This is required because KiCad's pcbnew module is not pip-installable
    and lives in platform-specific locations.

    Returns:
        str: Path to Python interpreter to use (for subprocess calls)
    """
    system = platform.system()

    if system == "Darwin":  # macOS
        # Check for custom path environment variables
        custom_path = os.environ.get("KICAD_CUSTOM_PATH")
        custom_version = os.environ.get("KICAD_CUSTOM_VERSION")

        if custom_path and custom_version:
            kicad_app_path = Path(custom_path)
            version = custom_version
        else:
            # Try KiCad 7/6 first (priority order)
            kicad_paths = [
                Path("/Applications/KiCad/KiCad.app"),  # KiCad 6/7
                Path("/Applications/Kicad/kicad.app"),  # KiCad 5
            ]

            kicad_app_path = None
            for path in kicad_paths:
                if path.exists():
                    kicad_app_path = path
                    break

            if not kicad_app_path:
                print("ERROR: KiCad installation not found on macOS", file=sys.stderr)
                print("Searched paths:", file=sys.stderr)
                for p in kicad_paths:
                    print(f"  - {p}", file=sys.stderr)
                print("\nYou can set KICAD_CUSTOM_PATH environment variable", file=sys.stderr)
                sys.exit(1)

        # Add KiCad Python paths (try multiple potential locations)
        python_site_packages = [
            kicad_app_path / "Contents/Frameworks/python/site-packages",  # KiCad 5/6
            kicad_app_path / "Contents/Frameworks/Python.framework",      # KiCad 6/7
        ]

        for path in python_site_packages:
            if path.exists():
                sys.path.insert(0, str(path))

        # Add kicad-cli to PATH for schematic export
        kicad_cli_path = kicad_app_path / "Contents/MacOS"
        if kicad_cli_path.exists():
            os.environ["PATH"] = f"{kicad_cli_path}:{os.environ['PATH']}"

        # Return KiCad's Python interpreter path
        python_bin = kicad_app_path / "Contents/Frameworks/Python.framework/Versions/Current/bin"
        python3 = python_bin / "python3"
        python = python_bin / "python"

        if python3.exists():
            return str(python3)
        elif python.exists():
            return str(python)
        else:
            return sys.executable

    elif system == "Linux":
        # KiCad 7 path
        linux_paths = [
            "/usr/lib/kicad/lib/python3/dist-packages/",
        ]

        for path in linux_paths:
            if os.path.exists(path):
                sys.path.insert(0, path)

        # Set LD_LIBRARY_PATH for KiCad libraries
        lib_path = "/usr/lib/kicad/lib/x86_64-linux-gnu/"
        if os.path.exists(lib_path):
            ld_library_path = os.environ.get("LD_LIBRARY_PATH", "")
            os.environ["LD_LIBRARY_PATH"] = f"{lib_path}:{ld_library_path}"

        return "/usr/bin/python3"

    elif system == "Windows":
        # TODO: Add Windows KiCad paths when known
        print("WARNING: Windows support not fully tested", file=sys.stderr)
        return sys.executable

    else:
        print(f"WARNING: Unknown platform {system}", file=sys.stderr)
        return sys.executable


def main_kidiff():
    """Entry point for kidiff command."""
    # Setup KiCad Python paths before importing kidiff modules
    setup_kicad_python_path()

    # Now import and run the main kidiff module
    # Import here to ensure paths are set up first
    from kidiff.kidiff import main
    main()


def main_plot_pcb():
    """Entry point for plot_kicad_pcb command."""
    # Setup KiCad Python paths before importing
    setup_kicad_python_path()

    # Import and run plot_kicad_pcb
    from kidiff.plot_kicad_pcb import main
    main()


if __name__ == "__main__":
    # Determine which command was called
    script_name = os.path.basename(sys.argv[0])
    if "plot" in script_name:
        main_plot_pcb()
    else:
        main_kidiff()
