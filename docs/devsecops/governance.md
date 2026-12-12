# StatusPulse — CI Security and Governance

## 1. Objective

Integrate automated security and quality controls throughout the development lifecycle using a Shift Left Security approach.

Owner: Mohamed BAYMIK.

Branch: feature/mohamed-ci-governance.

## 2. Implemented Controls

| Tool | Purpose | Implementation |
|---|---|---|
| Gitleaks 8.30.1 | Secret detection | Local and CI |
| pre-commit 4.7.0 | Local automated checks | Git hooks |
| Ruff 0.11.13 | Python linting | Pre-commit |
| Prettier 3.6.2 | Frontend formatting | Pre-commit |
| Hadolint 2.14.0 | Dockerfile linting | Pre-commit |
| actionlint 1.7.12 | Workflow validation | Local and CI |
| CODEOWNERS | Code ownership | Manual review reference |
| Dependabot | Dependency updates | Configuration prepared |
| Dependency Change Review | Dependency change reporting | GitHub Actions |
| OpenSSF Scorecard 5.7.0 | Security posture assessment | Local and CI |
| Branch governance | Merge and review procedures | Manual policy |

## 3. Security Architecture

Local development:

Developer → Git staging → Pre-commit → Git commit → Git push.

Continuous integration:

GitHub Actions → Gitleaks + actionlint → Dependency Change Review → Scorecard assessment → Manual review.

Application vulnerability scanning is handled by the corresponding backend, frontend and container security workflows.

## 4. Security Policy

- Detected secrets must fail the applicable CI checks.
- Invalid GitHub Actions workflows must fail validation.
- Critical vulnerabilities must be addressed according to the team security policy.
- High-severity findings must be reviewed.
- Security exceptions must be documented and justified.
- Real credentials must never be committed.
- GitHub Actions permissions must follow least privilege.
- External GitHub Actions should be pinned to immutable commit SHAs.

## 5. GitHub Free Limitations

StatusPulse is hosted in a private GitHub Free repository.

Native branch protection and automatic CODEOWNERS enforcement are unavailable.

Compensating controls:

- Manual code ownership.
- Documented branch governance.
- Independent Pull Request reviews.
- Pull Request security checklist.
- Manual verification of mandatory CI results.

Native Dependency Review is replaced by a dependency change reporting workflow.

This alternative identifies changed dependency-related files but does not directly detect newly introduced vulnerabilities.

OpenSSF Scorecard uses local repository analysis. GitHub-specific governance checks are not fully evaluated.

## 6. Validation Results

| Test | Result |
|---|---|
| Gitleaks Git history scan — 36 commits | Passed |
| Gitleaks local file scan | Passed |
| Synthetic secret detection | Passed |
| Local commit blocking | Passed |
| Valid workflow validation | Passed |
| Invalid workflow detection | Passed |
| CI security self-tests | Successful workflow execution |
| Ruff | Passed |
| Hadolint | Passed |
| Prettier | Three frontend files require formatting |
| Dependency Change Review | Local and push tests passed |
| OpenSSF Scorecard | Local and CI execution passed |

## 7. Scorecard Results

- Initial local assessment: 6.7/10.
- Local assessment after SECURITY.md: 7.5/10.
- GitHub Actions assessment: 7.6/10.

Scorecard is advisory. A high score does not guarantee the absence of vulnerabilities.

## 8. Remaining Improvements

- Frontend formatting corrections.
- Docker image digest pinning.
- Python dependency hash pinning.
- Alignment of tool versions and configurations across the team.
- npm dependency monitoring once package.json is integrated.
- Dependabot execution verification after merging into main.
- Pull Request-triggered workflow validation.
- Integration with the main CI pipeline.

## 9. Related Documentation

- SECURITY.md
- docs/devsecops/branch-governance.md
- docs/devsecops/CI-CONTRACT.md
- docs/devsecops/setup.md
- .github/CODEOWNERS
- .github/pull_request_template.md

Status: Individual implementation validated. Team integration and policy approval pending.
