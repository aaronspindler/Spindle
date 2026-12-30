# Reporting a security issue

Please report privately. Do not include vulnerability details in public
issues, pull requests or discussions.

1. Use **Report a vulnerability** in the repository's
   [Security tab](https://github.com/aaronspindler/Spindle/security) if GitHub
   offers it. [Private reporting](https://docs.github.com/en/code-security/how-tos/report-and-fix-vulnerabilities/report-privately)
   depends on repository settings.
2. Otherwise contact the maintainer using the public email on
   [@aaronspindler's profile](https://github.com/aaronspindler). Ask for a
   private channel first if the report is sensitive. If no contact method is
   visible, request one in a public issue without disclosing the problem.

Include the affected commit, environment, impact, minimal synthetic
reproduction and any safe workaround. Never send credentials, real
handwriting, transcript excerpts, model output, database dumps or vaults.
Coordinate disclosure with the maintainer.

Spindle is pre-release. The development branch is the current focus.
There is no supported production release or guaranteed response window.
If a secret or private file has already been exposed, restrict access,
revoke affected credentials and notify the maintainer privately. Removing
the latest copy alone cannot recall prior copies.

For design and development safeguards see
[security and privacy](docs/architecture/security-and-privacy.md).
