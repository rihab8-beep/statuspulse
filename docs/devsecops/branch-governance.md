# StatusPulse Branch Governance Policy

## 1. Repository Constraints

- Private GitHub repository.
- GitHub Free subscription.
- Native branch protection is unavailable.
- Code ownership is managed manually.

## 2. Branching Strategy

- main: stable application version.
- feature/*: development and integration.
- fix/*: bug fixes.
- security/*: security remediation.

## 3. Pull Request Rules

- Direct pushes to main are prohibited by team policy.
- All changes must go through a Pull Request.
- At least one independent reviewer must approve.
- All applicable mandatory CI checks must pass.
- Authors must not approve their own changes.
- Security findings must be reviewed before merging.
- Force pushes to main are prohibited by team policy.

## 4. Mandatory Security Checks

- Gitleaks secret detection.
- actionlint workflow validation.
- Backend security and quality checks.
- Frontend security and quality checks.
- Container security checks.

Dependency Change Review findings must be reviewed.

OpenSSF Scorecard is advisory and does not impose
a minimum score.

## 5. Code Ownership

Reviewers must be selected according to
.github/CODEOWNERS.

## 6. Merge Authorization

The repository owner coordinates final merges
after verifying all applicable checks and approvals.

## 7. Limitations

These rules constitute a manual governance policy.
They are not technically enforced by GitHub Free
on this private repository.

Status: Proposed policy pending team approval.
