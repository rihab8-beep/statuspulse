# StatusPulse — CI Security and Governance Policy

## 1. Scope

- Secret detection
- Repository governance
- GitHub Actions security
- Dependency security
- Local pre-commit controls

## 2. Tools

| Tool | Purpose |
|---|---|
| Gitleaks | Secret detection |
| pre-commit | Local security and quality checks |
| CODEOWNERS | Code ownership |
| Branch Protection | Protect the main branch |
| actionlint | GitHub Actions workflow validation |
| OpenSSF Scorecard | Repository security assessment |
| Dependabot | Automated dependency updates |
| Dependency Review | Vulnerable dependency detection in PRs |

## 3. Security policy

- Detected secrets must block the CI.
- Invalid GitHub Actions workflows must block the CI.
- Critical dependency vulnerabilities must block the CI.
- High vulnerabilities must be reported and reviewed.
- Security exceptions must be documented and justified.
- Real credentials must never be committed.
- Example credentials must be explicitly identified.

## 4. Repository governance

- Direct pushes to main must be prohibited.
- Pull Requests are mandatory.
- At least one independent approval is required.
- Required CI checks must pass before merging.
- Force pushes and branch deletion must be prohibited.
- GitHub Actions permissions must follow least privilege.
- Third-party actions should be pinned to immutable commit SHAs.

## 5. Dependency management

Dependabot must monitor:

- Python dependencies in /backend.
- Docker images in /backend, /frontend and /db.
- GitHub Actions workflows.
- npm dependencies once the frontend package manifest is available.

## 6. CI integration contract

Owner: Mohamed BAYMIK.

Branch: feature/mohamed-ci-governance.

Reusable workflow: .github/workflows/governance-ci.yml.

Trigger: workflow_call.

Required controls:

- Gitleaks
- actionlint
- Dependency Review, when supported

Standalone controls:

- OpenSSF Scorecard
- Dependabot
- pre-commit

The main CI workflow is managed by Rihab.

## 7. Validation criteria

- A synthetic secret is detected and rejected.
- An invalid workflow is rejected.
- Valid commits pass local pre-commit checks.
- Dependabot configuration is recognized by GitHub.
- CODEOWNERS configuration is valid.
- Branch protection prevents unauthorized merges.
- Security checks are integrated into the main CI pipeline.

## 8. Constraints

GitHub features depend on repository visibility, subscription and administrator permissions.

Unsupported controls must be documented and must not be reported as successfully enforced.

Status: Draft — pending team validation.
