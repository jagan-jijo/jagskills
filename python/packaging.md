---
name: packaging
description: "Use when packaging or publishing a Python package: pyproject.toml essentials, uv build, wheel content verification, clean-venv install proof, direct-reference deps, module/package collision footguns."
---

# Python Packaging

## pyproject.toml Essentials

Every `{{...}}` token below is a required generation placeholder. Replace it from
the project's tested compatibility policy and fail validation if any remain.

```toml
[build-system]
requires = ["setuptools{{SETUPTOOLS_CONSTRAINT}}", "wheel{{WHEEL_CONSTRAINT}}"]
build-backend = "setuptools.build_meta"

[project]
name = "my-package"
version = "{{PACKAGE_VERSION}}"
description = "Short description"
readme = "README.md"
requires-python = "{{PYTHON_REQUIREMENT}}"
license = {text = "MIT"}
dependencies = []

[project.optional-dependencies]
dev = ["pytest{{PYTEST_CONSTRAINT}}", "ruff{{RUFF_CONSTRAINT}}", "mypy{{MYPY_CONSTRAINT}}"]

[project.urls]
Homepage = "https://github.com/user/package"
Documentation = "https://package.readthedocs.io"

[project.scripts]
mycli = "my_package.cli:main"

[tool.setuptools.packages.find]
where = ["src"]
```

## Building

```bash
uv build                     # Creates sdist + wheel in dist/
uvx twine check dist/*       # Validate metadata
```

## Publishing to PyPI

Prefer **trusted publishing** from CI (tag-triggered workflow, no stored token). For a manual publish, upload with twine via `uvx`:

```bash
uvx twine upload --repository testpypi dist/*  # Test first
uvx twine upload dist/*                        # Production
```

## Dependency Best Practices

For libraries, declare only compatibility ranges verified by the project; do not
copy exact application-lock pins into package metadata. Keep optional dependencies
feature-based:

```toml
[project.optional-dependencies]
cli = ["click{{CLICK_CONSTRAINT}}"]
```

## Including Package Data

```toml
[tool.setuptools.package-data]
my_package = ["py.typed", "data/*.json"]
```

```python
from importlib.resources import files
data = files("my_package.data").joinpath("file.json").read_text()
```

## Direct-Reference Dependencies Need a Real Build

A dependency such as `toolkit @ https://example.com/toolkit.whl` may resolve in an install dry run without invoking the build backend. With Hatchling, the real wheel build then fails unless direct references are explicitly allowed:

```toml
[project]
dependencies = [
    "toolkit @ https://example.com/releases/toolkit.whl",
]

[tool.hatch.metadata]
allow-direct-references = true
```

Do not use `uv pip install --dry-run .` as the packaging check for this case. It can report success without building the project. Run `uv build` (or a real `uv pip install .`) so the configured backend validates the metadata:

```bash
uv build
uvx twine check dist/*
```

Always inspect the wheel and install it clean before publishing:

```bash
uv build
uv run python -m zipfile -l dist/*.whl # list every file the wheel contains
# ^ confirm ALL your subpackages (my_pkg/, my_pkg/sub/) and data files are there,
#   not just the top-level module.
```

The most common footgun is over-narrow file selection. This ships *only* `server.py` and silently drops the whole `server/` package and `data/`:

```toml
# DON'T — over-narrow include drops everything else
[tool.hatch.build]
only-include = ["server.py"]

# DO — include the package (and any data dirs); let the backend walk it
[tool.hatch.build.targets.wheel]
packages = ["src/my_pkg"]
```

**Name-collision footgun:** never ship both a top-level module `foo.py` and a package directory `foo/`. The package shadows the module, so `import foo` resolves to the (often nearly empty) `foo/__init__.py`, and a console entry point `foo = "foo:main"` fails because that package has no `main`. Pick one — usually the package — and delete the other.

**Then prove it from a clean install, not from the source tree:**

```bash
uv venv /tmp/verify && uv pip install --python /tmp/verify/bin/python dist/*.whl
cd /tmp && /tmp/verify/bin/python -c "import my_pkg; my_pkg.submodule.real_func"
mycli --help                           # exercise each console script too
```

Run it from a directory *other than the repo root* — otherwise `import my_pkg` picks up the source tree on `sys.path` and "works" even when the wheel is empty. And assert on a *real symbol* (`my_pkg.submodule.real_func`), never just that the bare top-level name imports: `import foo` can succeed against a shadowing empty package and prove nothing. A CI smoke test that only does `import foo; print("ok")` is a false green — it passes whether or not the distributed package is usable.

## Checklist

### Before Release:
- [ ] pyproject.toml valid
- [ ] README.md informative
- [ ] LICENSE file exists
- [ ] Version set correctly
- [ ] twine check passes
- [ ] `uv run python -m zipfile -l dist/*.whl` shows every subpackage + data file
- [ ] Direct-reference dependencies pass a real backend build (not only install dry-run)
- [ ] No module/package name collision (no foo.py AND foo/)
- [ ] Installed the wheel into a clean venv and imported a real submodule symbol from a directory outside the repo (not just the top-level name)
- [ ] Each console script runs after a clean install

### After Release:
- [ ] pip install works
- [ ] Import works
- [ ] GitHub release created
