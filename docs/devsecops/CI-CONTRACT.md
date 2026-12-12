# StatusPulse — Governance CI Integration Contract

## 1. Ownership

- Governance CI: Mohamed BAYMIK.
- Main CI orchestration: Rihab ANOUAR.

## 2. Reusable Workflow

Path: .github/workflows/governance-ci.yml

Trigger: workflow_call

Required permissions:

- contents: read

Required inputs: None.

Required additional secrets: None.

## 3. Integration into the Main Pipeline

Add the following job under jobs in ci.yml:

```yaml
governance:
  permissions:
    contents: read
  uses: ./.github/workflows/governance-ci.yml
```

The workflow executes two independent jobs:

- Secret Detection — Gitleaks.
- Workflow Validation — actionlint.

Both jobs must succeed for the governance job to succeed.

## 4. Security Gate

The final security gate must include governance among its dependencies alongside the applicable backend, frontend and container security jobs.

The final gate must verify job results and fail when a mandatory security control fails.

Exact job identifiers must be coordinated with the main CI workflow owner.

## 5. Standalone Workflows

Dependency Change Review:

- File: .github/workflows/dependency-review.yml.
- Trigger: Pull Requests targeting main and temporary feature branch pushes.
- Purpose: Report dependency-related changes.
- Findings require manual review.

OpenSSF Scorecard:

- File: .github/workflows/scorecard.yml.
- Trigger: Pull Requests, selected pushes and weekly scheduled execution.
- Purpose: Advisory repository security assessment.
- No minimum score is enforced.

Dependabot:

- File: .github/dependabot.yml.
- Execution begins after configuration is integrated into main, subject to GitHub settings.

## 6. Integration Requirements

- Main CI must run on Pull Requests targeting main.
- Governance CI must be called by the main CI workflow.
- Mandatory security checks must not be configured to ignore failures.
- Temporary feature branch triggers may be removed after integration.
- Tool versions and shared linting configurations must be aligned.
- Manual approval is required under the proposed branch governance policy.

## 7. Limitations

GitHub Free does not technically enforce the proposed merge restrictions on this private repository.

Dependency Change Review and Scorecard findings require manual review.

Status: Ready for integration. End-to-end integration pending.
