# Python Auditor Profile

Use this profile when Phase A finds `pyproject.toml`, `setup.py`, `setup.cfg`, `requirements*.txt`,
`poetry.lock`, `uv.lock`, `Pipfile`, `.py` source, or Python CI jobs.

## Audit Focus

- Packaging and imports: verify package discovery, editable-install assumptions, namespace packages,
  entry points, optional extras, and files that might be hidden by `.gitignore`.
- Dependency boundaries: separate runtime, test, docs, and dev-only dependencies; catch undeclared
  transitive imports that pass locally only because a dev extra is installed.
- Tests: run the canonical full suite; check fixtures for order dependence, network reliance,
  clock/randomness flake, and tests that assert implementation details instead of behavior.
- Types and data validation: inspect `py.typed`, mypy/pyright config, Pydantic/dataclass boundaries,
  `None` handling, serialization round trips, and user-facing error messages.
- Concurrency and IO: audit async cancellation, context-manager cleanup, file descriptor lifetime,
  multiprocessing picklability, and path handling across platforms.
- Numeric and ML code: verify dtype/device behavior, train vs eval modes, seeding, tolerances,
  reference parity, and benchmark build mode before publishing numbers.
- CLI/config: check `argparse`/Click/Typer defaults, environment-variable precedence, YAML/TOML
  parsing, secrets handling, and reproducible config examples.

## Gate Hints

Detect the repo's chosen tools before prescribing commands. Common full gates include `pytest`,
`python -m unittest`, `ruff check`, `mypy`, `pyright`, `tox`, `nox`, `uv run`, and package build
checks such as `python -m build`.
