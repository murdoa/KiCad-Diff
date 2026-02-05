# Contributing to KiCad-Diff

Thank you for your interest in contributing to KiCad-Diff! This document provides guidelines and instructions for contributing.

## Development Setup

### 1. Clone the Repository

```bash
git clone https://github.com/Gasman2014/KiCad-Diff.git
cd KiCad-Diff
```

### 2. Install in Development Mode

```bash
# Install with development dependencies
pip install -e ".[dev]"

# On macOS, include macOS-specific dependencies
pip install -e ".[dev,macos]"
```

### 3. Verify Installation

```bash
# Check that commands are available
which kidiff
which plot_kicad_pcb

# Run with --help
kidiff --help
plot_kicad_pcb --help
```

## Development Workflow

### Code Style

We follow PEP 8 guidelines with some modifications:

- **Line length**: Maximum 100 characters
- **Formatting**: Use Black for automatic formatting
- **Linting**: Use Ruff for code quality checks
- **Type hints**: Encouraged but not required

### Formatting Your Code

Before submitting changes, format your code:

```bash
# Format all Python files
black kidiff/

# Check for linting issues
ruff check kidiff/

# Auto-fix linting issues where possible
ruff check --fix kidiff/
```

### Running Tests

Currently, the test suite is minimal. When available:

```bash
# Run all tests
pytest

# Run with coverage
pytest --cov=kidiff --cov-report=term-missing

# Run specific test file
pytest tests/test_version.py
```

## Making Changes

### Branch Naming

Use descriptive branch names:

- `feature/add-new-scm-support` - New features
- `fix/pcb-plotting-bug` - Bug fixes
- `docs/update-installation` - Documentation updates
- `refactor/improve-cli` - Code refactoring

### Commit Messages

Write clear, descriptive commit messages:

```
Add support for Mercurial version control

- Implement Mercurial SCM class
- Add hg command detection
- Update documentation with Mercurial examples
```

**Format:**
- First line: Brief summary (50 characters or less)
- Blank line
- Detailed description with bullet points if needed

### Testing Your Changes

1. **Manual Testing**: Test your changes with a real KiCad project
2. **Multiple Platforms**: If possible, test on Linux and macOS
3. **Multiple KiCad Versions**: Test with KiCad 5, 6, and 7 if applicable
4. **SCM Integration**: Test with Git, SVN, or Fossil as appropriate

## Pull Request Process

### 1. Prepare Your Branch

```bash
# Make sure you're up to date
git checkout master
git pull origin master

# Create a new branch
git checkout -b feature/your-feature-name

# Make your changes and commit
git add .
git commit -m "Your commit message"
```

### 2. Push and Create PR

```bash
# Push your branch
git push origin feature/your-feature-name

# Create pull request on GitHub
```

### 3. PR Description

Include in your pull request:

- **What**: What changes you made
- **Why**: Why the changes were necessary
- **How**: How you implemented the changes
- **Testing**: How you tested the changes
- **Screenshots**: If applicable, include before/after screenshots

**Example:**
```markdown
## Summary
Add support for comparing schematic files in addition to PCB files.

## Motivation
Users requested the ability to diff schematic changes in the same way
as PCB changes.

## Changes
- Extended plot_kicad_pcb.py to handle .kicad_sch files
- Added schematic layer parsing
- Updated CLI to accept schematic files

## Testing
- Tested with KiCad 6 and 7 schematics
- Verified on Linux and macOS
- Tested with multi-sheet schematics
```

### 4. Code Review

- Respond to feedback constructively
- Make requested changes in new commits
- Push updates to your branch (they'll appear in the PR)
- Once approved, maintainers will merge your PR

## Reporting Issues

When reporting bugs or requesting features:

### Bug Reports

Include:

1. **Environment**:
   - Operating system and version
   - Python version
   - KiCad version
   - KiCad-Diff version

2. **Description**: Clear description of the issue

3. **Steps to Reproduce**:
   ```
   1. Run command: kidiff board.kicad_pcb -a HEAD -b HEAD~1
   2. Observe error message
   ```

4. **Expected Behavior**: What you expected to happen

5. **Actual Behavior**: What actually happened

6. **Terminal Output**: Full terminal output (use ` ```bash ` code blocks)

7. **Screenshots**: If applicable

### Feature Requests

Include:

1. **Use Case**: Describe the problem you're trying to solve

2. **Proposed Solution**: Your idea for how it should work

3. **Alternatives**: Other approaches you've considered

4. **Examples**: Examples from other tools if relevant

## Development Guidelines

### Adding New Features

1. **Check Existing Issues**: See if someone else is working on it
2. **Discuss First**: For large features, open an issue to discuss before implementing
3. **Keep It Simple**: Start with a minimal working implementation
4. **Documentation**: Update README.md and inline documentation
5. **Tests**: Add tests for new functionality (when test framework is available)

### Project Structure

```
KiCad-Diff/
├── kidiff/                 # Main package
│   ├── __init__.py        # Package initialization with version
│   ├── cli.py             # Entry points and KiCad path setup
│   ├── kidiff.py          # Main diff logic
│   ├── plot_kicad_pcb.py  # PCB plotting functionality
│   ├── settings.py        # Global settings and utilities
│   ├── kidiff_gui.py      # GUI dialog for commit selection
│   ├── kidiff_wxglade.py  # wxGlade generated code
│   ├── assets/            # HTML, CSS, JS for web interface
│   └── scms/              # Version control system adapters
│       ├── git.py
│       ├── svn.py
│       ├── fossil.py
│       └── generic.py
├── tests/                  # Test suite (coming soon)
├── pyproject.toml          # Package configuration
├── README.md               # User documentation
└── CONTRIBUTING.md         # This file
```

### Code Organization

- **kidiff/cli.py**: Platform detection and KiCad path setup
- **kidiff/kidiff.py**: Main application logic
- **kidiff/plot_kicad_pcb.py**: PCB plotting using KiCad's pcbnew API
- **kidiff/scms/**: SCM adapters should inherit from `generic.scm`
- **kidiff/assets/**: Static files for web interface

### Adding SCM Support

To add support for a new version control system:

1. Create `kidiff/scms/yourscm.py`
2. Inherit from `kidiff.scms.generic.scm`
3. Implement required methods:
   - `get_boards()`: Extract board files from commits
   - `get_pages()`: Extract schematic files from commits
   - `get_artefacts()`: List available commits
   - `split_repo_path()`: Parse repository path
4. Add detection logic to `kidiff/kidiff.py`
5. Update documentation

## Questions?

- **Issues**: Open a GitHub issue for questions
- **Discussions**: Use GitHub Discussions for general questions
- **Email**: Contact the maintainers (see README)

## Code of Conduct

- Be respectful and constructive
- Welcome newcomers
- Focus on the code, not the person
- Assume good intentions

## License

By contributing to KiCad-Diff, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing to KiCad-Diff!
