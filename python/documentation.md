---
name: documentation
description: "Use when writing Python project docs: Google-style docstrings, Sphinx setup (furo + autodoc + napoleon), README template, ReadTheDocs config."
---

# Python Documentation

## Docstring Style

Match the project's existing style (Google shown; use Sphinx `:param:` style if that's the repo convention — see `.jagskill`). Every module, class, and public function gets a docstring.

```python
def encode(latitude: float, longitude: float, *, precision: int = 12) -> str:
    """Encode geographic coordinates to a quadtree string.

    Args:
        latitude: The latitude in degrees (-90 to 90).
        longitude: The longitude in degrees (-180 to 180).
        precision: Number of characters in output. Defaults to 12.

    Returns:
        A string representing the encoded location.

    Raises:
        ValidationError: If coordinates are out of valid range.

    Example:
        >>> encode(37.7749, -122.4194)
        '9q8yy9h7wr3z'
    """
```

## Sphinx Quick Setup

```bash
# Install
uv add --dev sphinx furo myst-parser sphinx-copybutton

# Initialize
sphinx-quickstart docs/
```

**conf.py essentials:**
```python
extensions = [
    'sphinx.ext.autodoc',
    'sphinx.ext.napoleon',  # Google docstrings
    'myst_parser',          # Markdown support
]
html_theme = 'furo'
```

## pyproject.toml Dependencies

The constraint tokens are required placeholders. Replace them from the project's
tested support policy and reject unresolved tokens before commit.

```toml
[project.optional-dependencies]
docs = [
    "sphinx{{SPHINX_CONSTRAINT}}",
    "furo{{FURO_CONSTRAINT}}",
    "myst-parser{{MYST_PARSER_CONSTRAINT}}",
]
```

## README Template

```markdown
# Package Name

[![PyPI](https://badge.fury.io/py/package.svg)](https://pypi.org/project/package/)

Short description of what it does.

## Installation

uv add package

## Quick Start

from package import function
result = function(args)

## Documentation

Full docs at [package.readthedocs.io](https://package.readthedocs.io/)
```

## ReadTheDocs (.readthedocs.yaml)

Replace these placeholders with values supported by the project and current
ReadTheDocs documentation:

```yaml
version: <config-schema>
build:
  os: <runner-image>
  tools:
    python: "<python-version>"
  sphinx:
    configuration: docs/conf.py
python:
  install:
    - method: pip
      path: .
      extra_requirements: [docs]
```

For detailed setup, see the official Sphinx and ReadTheDocs documentation.
