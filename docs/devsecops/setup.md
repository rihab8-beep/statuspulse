# StatusPulse — Developer Security Setup

## 1. Prerequisites

- Git.
- Python and pip.
- Internet access for initial tool installation.
- Gitleaks 8.30.1.
- Hadolint 2.14.0.

Gitleaks and Hadolint must be installed from their official release pages and available in PATH. Verify downloaded binaries using published checksums when available.

## 2. Prepare the Python Environment

From the repository root:

```bash
python3 -m venv ~/.venvs/statuspulse-ci
source ~/.venvs/statuspulse-ci/bin/activate

python -m pip install pre-commit==4.7.0
```

## 3. Verify Required Tools

```bash
pre-commit --version
gitleaks version
hadolint --version
```

## 4. Activate Git Hooks

```bash
pre-commit validate-config
pre-commit install
pre-commit install-hooks
```

Pre-commit automatically prepares isolated environments for Ruff and Prettier.

## 5. Run Local Checks

```bash
pre-commit run --all-files
```

Run individual checks:

```bash
pre-commit run ruff --all-files
pre-commit run prettier --all-files
pre-commit run hadolint --all-files
```

Scan staged changes for secrets:

```bash
pre-commit run gitleaks
```

Scan the complete available Git history:

```bash
gitleaks git --config .gitleaks.toml \
  --log-opts="--all" --redact=100 .
```

Scan current local files:

```bash
gitleaks dir --config .gitleaks.toml --redact=100 .
```

## 6. Development Rules

- Work on a dedicated feature branch.
- Never commit real credentials.
- Resolve applicable pre-commit failures before committing.
- Request an independent review before merging.
- Verify CI results before approving a Pull Request.

## 7. Known Limitations

Pre-commit hooks must be activated individually on each developer machine.

The Gitleaks pre-commit hook scans staged changes, not the entire repository history.

Local hooks can be bypassed, so independent CI security checks remain necessary.

Existing frontend formatting findings must be resolved by the frontend owner.
