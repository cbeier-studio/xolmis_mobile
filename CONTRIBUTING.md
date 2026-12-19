# Contributing to Xolmis

Thank you for your interest in contributing to Xolmis! Here are some guidelines to help you get started.

## How to Contribute

- **Issues:** Before opening a new issue, check if a similar one already exists. If not, feel free to open a new one.
- **Pull Requests:** Make sure your code adheres to the project's style guidelines. Fork the repository, create a branch for your feature or fix, and submit a pull request (PR).

## Code Standards

Keep the code clean and well-documented. Use comments to explain complex parts and follow naming conventions.

For architecture and implementation conventions, follow:

- `AGENTS.md` (authoritative guide for architecture, data flow, and feature-specific rules)
- `.github/copilot-instructions.md` (operational guidance for AI-assisted coding)

Minimum standards for every change:

- Respect the layer boundaries: `screens/` -> `providers/` -> `data/daos/` -> `data/models/`
- Add/adjust tests when behavior changes
- Add localization keys in `lib/l10n/*.arb` for new user-facing text
- Do not manually edit generated files under `lib/generated/`

## Reporting Issues

If you find a bug or have a suggestion, create an issue on GitHub. Describe the problem or idea in detail so we can understand and assist as best as possible.

## Requirements

- **Tests:** If possible, include tests for your changes.
- **Documentation:** Update documentation as needed to reflect the changes made.
- **Validation:** Run `flutter analyze` and relevant tests before submitting a PR.

## Communication

If you have questions or want to discuss something, use GitHub issues or contact us at [hello@christianbeier.studio].

## Code of Conduct

All contributors must follow our [Code of Conduct](https://github.com/cbeier-studio/Xolmis/blob/main/CODE_OF_CONDUCT.md).

## Licensing of Contributions

Xolmis Mobile is licensed under the GNU General Public License v3.0 or later (`LICENSE.txt`) with an Additional Permission under Section 7 for distribution via the Apple App Store and Apple TestFlight (`LICENSE-APP-STORE-EXCEPTION.txt`).

By submitting a pull request or contribution to this repository, you agree that your contributions are licensed under the GNU GPL v3.0 or later **including** the Apple App Store exception described in `LICENSE-APP-STORE-EXCEPTION.txt`.

We appreciate your interest in contributing to Xolmis. Together, we can make this project even better!
