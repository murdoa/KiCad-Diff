"""KiCad-Diff: Visual diff tool for KiCad PCB files."""

__version__ = "2.0.0"
__author__ = "John Pateman"
__license__ = "MIT"

from kidiff.kidiff import (
    pcb_to_svg,
    sch_to_svg,
    get_project_scms,
    is_tool_available,
)

__all__ = [
    "__version__",
    "pcb_to_svg",
    "sch_to_svg",
    "get_project_scms",
    "is_tool_available",
]
