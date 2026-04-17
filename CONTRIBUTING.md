# Contributing

## Scope

This repository is used to distribute a ready-made 1C-Bitrix module.
The module source code must be placed in the `module/` directory.

## Basic rules

1. Do not change the internal module structure unless it is required by the module itself.
2. Keep installation instructions in `README.md` and `docs/INSTALL.md` up to date.
3. Document user-visible changes in `CHANGELOG.md`.
4. Avoid committing temporary archives, dumps, logs, and local IDE files.

## Release preparation

1. Update the changelog.
2. Verify installation instructions.
3. Make sure the module in `module/` is complete and ready for deployment.
4. Create a GitHub release with a short migration or upgrade note if needed.
