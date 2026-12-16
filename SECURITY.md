# StatusPulse Security Policy

## Supported Versions

Security fixes are applied to the current development
version on the main branch.

## Reporting a Vulnerability

Report security vulnerabilities privately to the
project maintainers:

- Mohamed: https://github.com/baymik-moh01
- Rihab: https://github.com/rihab8-beep

Do not disclose credentials, tokens or sensitive
vulnerability details in public issues.

## Vulnerability Handling

The team will:

1. Acknowledge the vulnerability report.
2. Assess its severity and impact.
3. Implement and test the appropriate fix.
4. Review the fix before merging.
5. Document the remediation internally.

The team aims to acknowledge reports within 48 hours,
subject to maintainer availability.

## Security Controls

StatusPulse implements:

- Gitleaks secret detection.
- Pre-commit security and quality checks.
- GitHub Actions workflow validation.
- Dependabot dependency updates.
- Dependency change reviews.
- OpenSSF Scorecard security assessments.
- Manual code ownership and review policies.

## Repository Governance

StatusPulse uses a private GitHub Free repository.
Unavailable native enforcement mechanisms are
handled through documented manual review procedures.

## Security Documentation

See docs/devsecops/governance.md for the internal
CI security and governance policy.
