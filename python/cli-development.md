---
name: building-python-clis
description: Builds command-line interfaces for Python libraries using Click or Typer. Covers command groups/subcommands, arguments vs options, shared state via Context, prompts, progress bars, colored output, shell completion, and CliRunner testing. Use when adding CLI functionality to a library or building standalone command-line tools.
---

# Python CLI Development

Run everything through `uv` (`uv add click` / `uv add typer`, `uv run mycli ...`).

## Framework Selection

- **Click** — mature, maximum control, largest plugin ecosystem. Best for established codebases or when you want zero magic between decorator and parser.
- **Typer** — thin type-hint layer on top of Click. Less boilerplate, inferred `--help`, `rich` output included. Best for new tools and teams already using type hints.
- **argparse** — zero dependencies, stdlib only. Use only when you cannot add a dependency.

Typer sits on Click's runtime so `typer.Context` exposes Click's context/objects directly. Do not mix both frameworks in one CLI's top-level app.

---

## Click

### Quick Start

```python
import click
from my_package import __version__

@click.group()
@click.version_option(version=__version__)
def cli():
    """My CLI tool."""

@cli.command()
@click.argument('input_file', type=click.Path(exists=True))
@click.option('--output', '-o', default='-', help='Output file')
@click.option('--verbose', '-v', is_flag=True)
def process(input_file, output, verbose):
    """Process an input file."""
    if verbose:
        click.echo(f"Processing {input_file}")

if __name__ == '__main__':
    cli()
```

### Command Groups and Subcommands

A `group` dispatches to `command`s. Nest groups for multi-level CLIs.

```python
@click.group()
def cli():
    """Top-level tool."""

@cli.group()
def db():
    """Database commands."""

@db.command()
@click.argument('name')
def create(name):
    click.echo(f"Creating {name}")

# uv run mycli db create mydb

cli.add_command(create, name='new')       # alias
cli.add_command(other_module.build)        # import from another file
```

Options on the group run before every subcommand:

```python
@click.group()
@click.option('--config', type=click.Path(), help='Config file path')
def cli(config):
    ...
```

### Arguments vs Options

Arguments are positional and required by default. Options are named flags. Prefer options for anything not obviously positional.

```python
@cli.command()
@click.argument('source_path')                           # required positional
@click.argument('destination_path', required=False)      # optional positional
@click.argument('input_files', nargs=-1)                 # variadic -> tuple
@click.option('--count', '-c', default=1, type=int, show_default=True)
@click.option('--name', '-n', multiple=True)             # repeatable -> tuple
@click.option('--force/--no-force', default=False)       # boolean flag pair
@click.option('--verbose', '-v', count=True)             # -vvv -> 3
@click.option('--mode', type=click.Choice(['fast', 'safe']), default='safe')
@click.option('--password', prompt=True, hide_input=True)
@click.option('--token', envvar='MYCLI_TOKEN')           # falls back to env var
def run(source_path, destination_path, input_files, count, name, force, verbose, mode, password, token):
    ...
```

Useful types: `click.Path(exists=True, dir_okay=False)`, `click.File('r')`, `click.INT`, `click.FLOAT`, `click.DateTime()`, `click.IntRange(0, 100)`.

```python
# Reject bad input via framework errors — exit codes and stderr handled automatically
if count < 1:
    raise click.BadParameter('must be >= 1', param_hint='--count')
raise click.UsageError('source and destination paths must differ')
```

### Shared State with Context

`click.Context` carries state between a group and its subcommands. Use `context.obj` for a shared object; `ensure_object` initializes it lazily.

```python
class State:
    def __init__(self):
        self.verbose = False

@click.group()
@click.option('--verbose', '-v', is_flag=True)
@click.pass_context
def cli(context, verbose):
    context.ensure_object(State)
    context.obj.verbose = verbose

@cli.command()
@click.pass_context
def status(context):
    if context.obj.verbose:
        click.echo('verbose on')
```

`make_pass_decorator` gives a typed shortcut:

```python
pass_state = click.make_pass_decorator(State, ensure=True)

@cli.command()
@pass_state
def status(state):
    click.echo(state.verbose)
```

Other context uses: `context.invoke(other_command, argument_value=1)`, `context.exit(2)`, `context.get_help()`, `context.abort()`.

### Prompts

```python
name   = click.prompt('Name')
count  = click.prompt('Count', default=1, type=int)
secret = click.prompt('Password', hide_input=True, confirmation_prompt=True)

if click.confirm('Continue?', abort=True):   # abort=True exits on "no"
    ...

message = click.edit('# initial text')       # open editor
click.echo_via_pager(long_text)              # pager for long output
```

Prefer `prompt=` on the option decorator over calling `click.prompt` inside the body — integrates with `--help` and lets non-interactive callers pass the value directly.

### Progress Bars

```python
# Known length
with click.progressbar(items, label='Processing') as bar:
    for item in bar:
        handle(item)

# Unknown length / manual update
with click.progressbar(length=total, label='Downloading') as bar:
    for chunk in stream:
        write(chunk)
        bar.update(len(chunk))

# Per-item detail
with click.progressbar(items, item_show_func=lambda i: i.name if i else '') as bar:
    for item in bar:
        handle(item)
```

Progress bars render to stderr and auto-hide when not a TTY, so piped output stays clean.

### Colored Output

`click.echo` is the portable print (handles encoding, stderr, strips color when redirected). `click.secho` adds styling.

```python
click.echo('plain')
click.echo('to stderr', err=True)
click.secho('Success', fg='green', bold=True)
click.secho('Error',   fg='red',   err=True)
click.echo(click.style('mixed ', fg='cyan') + 'normal')
```

Colors: `black red green yellow blue magenta cyan white` plus `bright_*`. Auto-disables on non-TTYs; force with `color=True`. On Windows use `click.echo` not `print` so ANSI codes are translated.

### Shell Completion

```bash
_MYCLI_COMPLETE=bash_source uv run mycli > ~/.mycli-complete.bash
echo '. ~/.mycli-complete.bash' >> ~/.bashrc

_MYCLI_COMPLETE=zsh_source  uv run mycli > ~/.mycli-complete.zsh
_MYCLI_COMPLETE=fish_source uv run mycli > ~/.config/fish/completions/mycli.fish
```

Dynamic completions:

```python
def complete_env(ctx, param, incomplete):
    return [e for e in ('dev', 'staging', 'prod') if e.startswith(incomplete)]

@cli.command()
@click.option('--env', shell_complete=complete_env)
def deploy(env):
    ...
```

Return `click.shell_completion.CompletionItem(value, help='...')` for richer entries.

### Testing with CliRunner

`CliRunner` invokes commands in-process and captures output and exit code.

```python
from click.testing import CliRunner
from mypackage.cli import cli

def test_create():
    runner = CliRunner()
    result = runner.invoke(cli, ['db', 'create', 'mydb'])
    assert result.exit_code == 0
    assert 'Creating mydb' in result.output

def test_stdin():
    result = CliRunner().invoke(cli, ['run', '-'], input='data\n')
    assert result.exit_code == 0

def test_prompt():
    result = CliRunner().invoke(cli, ['login'], input='alice\nsecret\n')
    assert result.exit_code == 0

def test_error():
    result = CliRunner().invoke(cli, ['run', '--count', '0'])
    assert result.exit_code != 0
    assert isinstance(result.exception, SystemExit)

def test_writes_file():
    runner = CliRunner()
    with runner.isolated_filesystem():
        result = runner.invoke(cli, ['build', 'out.txt'])
        assert result.exit_code == 0
        assert open('out.txt').read()

# Inject a pre-built ctx.obj
runner.invoke(cli, ['status'], obj=State())
```

Pass `mix_stderr=False` to `CliRunner()` to read `result.stderr` separately from `result.output`.

---

## Typer

### Quick Start

```python
import typer

app = typer.Typer()

@app.command()
def greet(name: str, count: int = 1, formal: bool = False):
    """Greet someone."""
    greeting = "Good day" if formal else "Hi"
    for _ in range(count):
        typer.echo(f"{greeting}, {name}")

if __name__ == "__main__":
    app()
```

No default → positional argument. Has default → named option. Types drive parsing, validation, and `--help` automatically.

### Options and Arguments

Use `Annotated` to attach metadata while keeping the type hint clean.

```python
from typing import Annotated
from pathlib import Path
import typer

@app.command()
def process(
    src:      Annotated[Path,      typer.Argument(exists=True, dir_okay=False)],
    out:      Annotated[Path,      typer.Option("--out", "-o")] = Path("-"),
    count:    Annotated[int,       typer.Option(min=1, max=100)] = 1,
    tags:     Annotated[list[str], typer.Option()] = [],           # repeatable
    token:    Annotated[str,       typer.Option(envvar="MYCLI_TOKEN")] = "",
    password: Annotated[str,       typer.Option(prompt=True, hide_input=True)] = "",
    verbose:  Annotated[bool,      typer.Option("--verbose", "-v")] = False,
):
    ...
```

Fixed choice set via `Enum`:

```python
from enum import Enum

class Mode(str, Enum):
    fast = "fast"
    safe = "safe"

@app.command()
def run(mode: Annotated[Mode, typer.Option()] = Mode.safe):
    typer.echo(mode.value)
```

Error / exit:

```python
raise typer.BadParameter("message")
raise typer.Exit(code=1)
```

### Subcommand Apps

```python
app = typer.Typer()
db  = typer.Typer()
app.add_typer(db, name="db", help="Database commands.")

@db.command()
def create(name: str):
    typer.echo(f"Creating {name}")

# uv run mycli db create mydb
```

Share state with a callback:

```python
@app.callback()
def main(ctx: typer.Context, verbose: bool = False):
    ctx.obj = {"verbose": verbose}

@db.command()
def status(ctx: typer.Context):
    if ctx.obj["verbose"]:
        typer.echo("verbose on")
```

`@app.callback()` runs before any subcommand. `typer.Context` is Click's context (`ctx.obj`, `ctx.invoke`, `ctx.exit`).

### Progress and Rich Output

```python
typer.echo("plain")
typer.secho("Success", fg=typer.colors.GREEN, bold=True)
typer.secho("Error",   fg=typer.colors.RED,   err=True)

# Simple progress (rich bundled with Typer)
from rich.progress import track
for item in track(items, description="Processing..."):
    handle(item)

# Full control
from rich.progress import Progress
with Progress() as progress:
    task = progress.add_task("Downloading", total=len(chunks))
    for chunk in chunks:
        write(chunk)
        progress.advance(task)
```

`rich` also provides `rich.print`, tables, and syntax highlighting. `--help` renders through it automatically.

### Testing

```python
from typer.testing import CliRunner
from my_package.cli import app

runner = CliRunner()

def test_greet():
    result = runner.invoke(app, ["Alice", "--count", "2"])
    assert result.exit_code == 0
    assert result.output.count("Alice") == 2

def test_subcommand():
    result = runner.invoke(app, ["db", "create", "mydb"])
    assert result.exit_code == 0
    assert "Creating mydb" in result.output

def test_prompt():
    result = runner.invoke(app, ["login"], input="secret\n")
    assert result.exit_code == 0

def test_error():
    result = runner.invoke(app, ["process", "missing.txt"])
    assert result.exit_code != 0
```

Same `exit_code`, `output`, `exception` fields as Click's runner. Pass `mix_stderr=False` to read `result.stderr` separately.

---

## Entry Point (pyproject.toml)

Replace constraint tokens from the project's tested compatibility policy; do not
ship unresolved template tokens.

```toml
[project.scripts]
mycli = "my_package.cli:cli"    # Click: the group object
# mycli = "my_package.cli:app"  # Typer: the Typer() instance

[project.optional-dependencies]
cli = ["click{{CLICK_CONSTRAINT}}"]  # or ["typer{{TYPER_CONSTRAINT}}"]
```

---

## CLI Checklist

```
Setup:
- [ ] Entry point in pyproject.toml
- [ ] --help works for all commands
- [ ] --version displays version

UX:
- [ ] Errors go to stderr with non-zero exit
- [ ] Helpful error messages
- [ ] stdin/stdout support where appropriate

Testing:
- [ ] Tests for all commands
- [ ] Test error cases
- [ ] Test stdin/prompt handling
```
