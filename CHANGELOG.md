# Changelog

All notable changes to this project will be documented in this file.

The format is based on Keep a Changelog.

## [Unreleased]

## [1.0.1] - 2026-06-04

### Fixed

- Relative link to `docs/INSTALL.md` in `README.md` (was an absolute local path).
- License metadata in module `composer.json` (`proprietary` → `MIT`) to match the repository LICENSE.
- Dropped PHP 8.2+/8.3+ syntax (typed class constants, enum property fetch in a constant expression default) so the module parses on PHP 8.1 as declared in `composer.json`.

### Added

- `SECURITY.md` with a vulnerability disclosure policy.
- CI workflow running `php -l` against PHP 8.1, 8.2 and 8.3.
- Copyright holder in `LICENSE`.

## [1.0.0] - 2026-04-17

### Added

- Initial repository structure for publishing a Bitrix module on GitHub.

[Unreleased]: https://github.com/DeemMoor/loghouse/compare/v1.0.1...HEAD
[1.0.1]: https://github.com/DeemMoor/loghouse/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/DeemMoor/loghouse/releases/tag/v1.0.0
