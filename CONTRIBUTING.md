# Contributing

Thank you for improving JLabTextQuickLook.

1. Fork the repository and create a focused branch.
2. Make the smallest change that solves the issue.
3. Run `./scripts/test.sh`.
4. Open a pull request describing the behavior change and validation.

Do not commit real experiment data, credentials, signing certificates, Apple
API keys, or generated application bundles. Add only small synthetic fixtures
that contain no private or sensitive information.

For a new filename extension, add its exported UTI declaration, document it,
add a synthetic fixture, and extend the test expectations in the same pull
request.
