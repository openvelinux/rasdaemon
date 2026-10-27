# Security and Responsible Disclosure

This repository maintains a downstream packaging branch of
[rasdaemon](https://github.com/mchehab/rasdaemon). The upstream project is the
preferred place for generic security fixes.

## Reporting a vulnerability

- **Issues in upstream rasdaemon**: report them privately to the upstream
  maintainer at **mchehab@kernel.org**, following the upstream
  [SECURITY.rst](https://github.com/mchehab/rasdaemon/blob/master/SECURITY.rst).
  Do not open a public issue for a suspected vulnerability.
- **Issues specific to this downstream branch or its packaging**: use GitHub's
  private vulnerability reporting (*Report a vulnerability* under the
  *Security* tab). If private reporting is unavailable, reach the repository
  maintainers through the organization's published security contact. Do not
  disclose publicly before a fix is available.

When available, please include:

- the affected release/tag and architecture (amd64 or arm64)
- the kernel, distribution and configuration where it was observed
- steps, traces, or code sufficient to reproduce the issue
- the expected versus observed security impact
- any proposed patch or mitigation

Receipt, investigation and remediation are handled on a best-effort basis.
Please avoid public disclosure until the issue has been reviewed; maintainers
may coordinate a disclosure date and identify the fix in public commits or
release notes after coordinated disclosure.

## Supported line

Best-effort security support is provided for the current `0.8.3-1` maintenance
line (Debian 12, amd64/arm64). Older branches are not supported. Generic fixes
are submitted upstream first and then backported here. Distributors and users
remain responsible for validating and rolling out updates in their own
environments.
