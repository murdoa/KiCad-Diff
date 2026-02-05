# KiCad-Diff

A Python program that compares revisions of KiCad PCBs.

The layers of a KiCad board are exported to SVG, and the output is presented as a gallery of images on a web page. Each layer pair can be compared, and the combined view clearly highlights where the layers differ from one another.

The diff output can be scrolled and zoomed in and out for closer inspection. The pair of "before and after" views will also pan and zoom together.

## Features

- Compare KiCad PCB layouts across different commits/revisions
- Support for Git, SVN, and Fossil version control systems
- Web-based interactive diff viewer with zoom and pan
- Side-by-side comparison with highlighted differences
- Optional schematic diffing (requires KiCad 7+ with kicad-cli)
- Standalone PCB plotting tool

## Installation

### Prerequisites

**Required:**
- Python 3.8 or later
- KiCad 5.x, 6.x, or 7.x installed
- At least one version control system: `git`, `svn`, or `fossil`
- Unix utilities: `diff` (standard on Unix/Linux systems)

**Optional:**
- `kicad-cli` (included with KiCad 7+) for schematic diffing

### Install from Source

**Minimal install (CLI with commit hashes only):**
```bash
git clone https://github.com/Gasman2014/KiCad-Diff.git
cd KiCad-Diff
pip install -e .
```

**With GUI support (file picker and commit selection dialog):**
```bash
pip install -e ".[gui]"
```

**For macOS users:**
```bash
pip install -e ".[gui,macos]"  # With GUI
# OR
pip install -e ".[macos]"      # Without GUI
```

**For development:**
```bash
pip install -e ".[dev,gui]"
```

### Platform-Specific Notes

#### macOS

On Apple Silicon Macs, you may need to set these environment variables before installing wxPython:

```bash
export CFLAGS=-I/$(brew --prefix)/include
export CXXFLAGS=-I/$(brew --prefix)/include
```

If KiCad is installed in a non-standard location, set:
```bash
export KICAD_CUSTOM_PATH="/path/to/KiCad.app"
export KICAD_CUSTOM_VERSION="7"  # or "6" or "5"
```

#### Linux (Ubuntu/Debian)

wxPython can be installed via system packages:
```bash
sudo apt install python3-wxgtk4.0
```

Then install KiCad-Diff:
```bash
pip install --no-deps -e .  # Skip wxPython if using system package
```

#### Nix / NixOS

**Note:** The Nix package builds **without wxPython/GUI** by default to avoid long compile times.
You must provide both PCB path and commit hashes:

```bash
# Try without installing (no GUI - must provide commits)
nix run github:Gasman2014/KiCad-Diff -- board.kicad_pcb -a HEAD -b HEAD~1

# Install to profile
nix profile install github:Gasman2014/KiCad-Diff

# Development shell (includes wxPython for GUI testing)
nix develop github:Gasman2014/KiCad-Diff

# Local development
nix develop
```

**Traditional Nix:**

```bash
# Build the package
nix-build

# Install with nix-env
nix-env -f default.nix -i

# For development, use nix-shell from the flake
nix-shell -p python311 python311Packages.wxpython kicad git
```

**NixOS System Configuration:**

Add to your `configuration.nix`:

```nix
{
  inputs.kicad-diff.url = "github:Gasman2014/KiCad-Diff";

  # In your configuration
  programs.kicad-diff.enable = true;
}
```

Or add directly to system packages:

```nix
{
  environment.systemPackages = [
    (import (builtins.fetchGit {
      url = "https://github.com/Gasman2014/KiCad-Diff";
      ref = "master";
    }))
  ];
}
```

## Usage

After installation, `kidiff` and `plot_kicad_pcb` commands are available from anywhere in your system.

### Basic Usage

```bash
# Interactive mode - launches GUI to select commits
kidiff board.kicad_pcb

# Compare specific commits
kidiff board.kicad_pcb -a abc123 -b def456

# With SVN
kidiff board.kicad_pcb -a r1 -b r3

# Force specific SCM (when multiple are available)
kidiff board.kicad_pcb --scm fossil

# List available commits
kidiff board.kicad_pcb --list-commits

# Disable web server (just generate images)
kidiff board.kicad_pcb --webserver-disable

# Custom output directory
kidiff board.kicad_pcb -o /tmp/my-diff

# Increase verbosity
kidiff board.kicad_pcb -vvv

# Plot frame borders
kidiff board.kicad_pcb --frame

# Show reference designators
kidiff board.kicad_pcb --numbers
```

### Plot a Single PCB

```bash
# Plot all layers to current directory
plot_kicad_pcb board.kicad_pcb

# Specify output directory
plot_kicad_pcb board.kicad_pcb -o output_folder/

# List available layers
plot_kicad_pcb board.kicad_pcb --list

# Quiet mode
plot_kicad_pcb board.kicad_pcb -q

# Verbose mode
plot_kicad_pcb board.kicad_pcb --verbose
```

### Command Line Options

```
usage: kidiff [-h] [-a COMMIT1_HASH] [-b COMMIT2_HASH] [-g] [-s SCM]
              [-d DISPLAY] [-p PORT] [-w] [-v] [-o OUTPUT_DIR]
              [-l] [-f] [-n] [-r] [PCB_PATH]

Kicad PCB visual diffs.

positional arguments:
  PCB_PATH              Kicad PCB path

optional arguments:
  -h, --help            show this help message and exit
  -a COMMIT1_HASH, --commit1-hash COMMIT1_HASH
                        Commit 1 hash
  -b COMMIT2_HASH, --commit2-hash COMMIT2_HASH
                        Commit 2 hash
  -g, --gui             Use gui
  -s SCM, --scm SCM     Select SCM (git, svn, fossil)
  -d DISPLAY, --display DISPLAY
                        Set DISPLAY value, default :1.0
  -p PORT, --port PORT  Set webserver port (default: 9092)
  -w, --webserver-disable
                        Does not execute webserver (just generate images)
  -v, --verbose         Increase verbosity (-vvv)
  -o OUTPUT_DIR, --output-dir OUTPUT_DIR
                        Set output directory. Default is '.kidiff'.
  -l, --list-commits    List commits and exit
  -f, --frame           Plot whole page frame
  -n, --numbers         Show reference designators
  -r, --remove          Remove output directory before generating
```

## Configuration

### Environment Variables

- **KICAD_CUSTOM_PATH**: Custom KiCad installation path (macOS)
  - Example: `/Applications/KiCad/KiCad.app`
- **KICAD_CUSTOM_VERSION**: KiCad version (5, 6, or 7)
  - Used with KICAD_CUSTOM_PATH on macOS

## Troubleshooting

### "KiCad installation not found"

Ensure KiCad is installed in a standard location, or set the `KICAD_CUSTOM_PATH` environment variable.

**Standard paths checked:**
- macOS: `/Applications/KiCad/KiCad.app`, `/Applications/Kicad/kicad.app`
- Linux: `/usr/lib/kicad/`

### "pcbnew module not found"

This means KiCad's Python libraries aren't being found. Check:
- KiCad is properly installed
- You're using Python 3.8 or later
- On macOS, you may need to use KiCad's bundled Python

### wxPython Installation Fails

**On macOS with Apple Silicon:**
```bash
export CFLAGS=-I/$(brew --prefix)/include
export CXXFLAGS=-I/$(brew --prefix)/include
pip install wxPython
```

**On Linux:**
Use the system package instead:
```bash
sudo apt install python3-wxgtk4.0  # Ubuntu/Debian
```

### Port Already in Use

If port 9092 is already in use, specify a different port:
```bash
kidiff board.kicad_pcb -p 8080
```

## Debugging

The program outputs diagnostic information to the terminal. If you encounter issues:

1. Run with increased verbosity: `kidiff board.kicad_pcb -vvv`
2. Test the plotting functionality directly: `plot_kicad_pcb board.kicad_pcb`
3. Check that your version control system is available: `git --version` (or `svn --version`, `fossil version`)

Please include terminal output when reporting issues.

## Development

### Setting Up Development Environment

```bash
git clone https://github.com/Gasman2014/KiCad-Diff.git
cd KiCad-Diff
pip install -e ".[dev]"
```

### Running Tests

```bash
pytest
```

### Code Formatting

```bash
black kidiff/
ruff check kidiff/
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for more details.

## Screenshots

<p align="center">
  <img src="https://github.com/Gasman2014/KiCad-Diff/raw/master/docs/gui.png" width="600" alt="Commits Selection GUI">
  <br>
  Commits Selection
  <br>
</p>

<p align="center">
  <img src="https://github.com/Gasman2014/KiCad-Diff/raw/master/docs/gallery.png" width="850" alt="Gallery view">
  <br>
  Gallery View
  <br>
</p>

<p align="center">
  <img src="https://github.com/Gasman2014/KiCad-Diff/raw/master/docs/triptych.png" width="850" alt="Triptych view">
  <br>
  Triptych view
  <br>
</p>

<p align="center">
  <img src="https://github.com/Gasman2014/KiCad-Diff/raw/master/docs/text.png" width="850" alt="Attributes Diff">
  <br>
  Attributes Diff
  <br>
</p>

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## Credits

Original author: John Pateman (@Gasman2014)
