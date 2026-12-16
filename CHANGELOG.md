# Changelog

All notable changes to this project are documented here. Entries are grouped by type; repetitive documentation, CI, and dependency-only maintenance is summarized.

## Unreleased

### Changed

- Raised the minimum Dart SDK constraint to `>=3.12.0 <4.0.0` for the current runtime dependency line.
- Updated runtime dependency constraints to the maximum resolvable line: `crypto` `^3.0.8`, `git` `^2.5.0`, `github` `^9.26.0`, `http` `^1.7.0`, `mustache_template` `^2.0.6`, `path` `^1.9.1`, `universal_io` `^2.3.1`, `yaml` `^3.1.4`.
- Updated development dependency constraints: `test` `^1.34.0`.
- Regenerated the embedded pubspec metadata used by the command-line tooling.

## 1.0.0

### Breaking

- Raised the SDK and generator dependency floors to the maintained toolchain line.

### Changed

- Advanced the package to the 1.x stabilization baseline as part of the fleet-wide major version reset.
- Migrated pubspec parsing from the discontinued `pubspec` package to maintained `pubspec_parse`.
- Corrected generated metadata synchronization and release automation defects.
- Implemented the `grinder_plus` executable entrypoint.

### Security

- GitHub bearer tokens are no longer serialized in configuration output.

### Fixed

- GitHub HTTPS, SSH, and SCP-style remotes now parse without Unix-only tools.
- Documented snake_case Homebrew configuration keys are honored.
- Added deterministic unit tests and restored format/test CI gates.

## 0.1.0+15

### Fixed

- Removed a single quote from the generated commit message.

### CI/Infra

- Dependency bump.

## 0.1.0+14

### Fixed

- Improved remote URL parsing and corrected the generated `meta.dart` comment lint warning.

### CI/Infra

- Dependency bump.

## 0.1.0+13

### Fixed

- Corrected the generated `meta.dart` comment lint warning.

### CI/Infra

- Dependency bump.

## 0.1.0+12

### Fixed

- Corrected the generated `meta.dart` comment lint warning.

### CI/Infra

- Dependency bump.

## 0.1.0+11

### CI/Infra

- Dependency bump.

## 0.1.0+10

### Fixed

- Made `meta.dart` generation recursive and corrected the package description.

### Docs

- Improved README.

## 0.1.0+9

### Fixed

- Fixed mustache escaping of variables in README.

## 0.1.0+8

### Added

- Repository information can be read from git.

### Docs

- Improved README.

## 0.1.0+7

### Docs

- Improved README.

## 0.1.0+6

### Docs

- Added documentation and ignored the generated build folder.

## 0.1.0+5

### Docs

- Added documentation and ignored the generated build folder.

## 0.1.0+4

### Docs

- Added documentation and ignored the generated build folder.

## 0.1.0+3

### Fixed

- Fixed the `meta.dart` path.

## 0.1.0+2

### Fixed

- Made `pt-release` a dependency of `pt-homebrew`.

## 0.1.0+1

### Added

- Added the publish task.

## 0.1.0

### Added

- Initial version.
