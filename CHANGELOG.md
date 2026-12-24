# Changelog

[![SemVer 2.0.0][📌semver-img]][📌semver] [![Keep-A-Changelog 1.0.0][📗keep-changelog-img]][📗keep-changelog]

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog][📗keep-changelog],
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html),
and [yes][📌major-versions-not-sacred], platform and engine support are part of the [public API][📌semver-breaking].
Please file a bug if you notice a violation of semantic versioning.

[📌semver]: https://semver.org/spec/v2.0.0.html
[📌semver-img]: https://img.shields.io/badge/semver-2.0.0-FFDD67.svg?style=flat
[📌semver-breaking]: https://github.com/semver/semver/issues/716#issuecomment-869336139
[📌major-versions-not-sacred]: https://tom.preston-werner.com/2022/05/23/major-version-numbers-are-not-sacred.html
[📗keep-changelog]: https://keepachangelog.com/en/1.0.0/
[📗keep-changelog-img]: https://img.shields.io/badge/keep--a--changelog-1.0.0-FFDD67.svg?style=flat

## [Unreleased]

### Added

- kettle-jem-template-20261206-002 - New optional `templates.include` / `templates.exclude` config keys layer durable per-project deviations over the template profile's default entries; both are re-applied on every templating run. Typical use: monorepos that lint at the root can exclude member RuboCop configs (`exclude: [.rubocop, .rubocop.yml, .rubocop_rspec.yml]`) without the profile sync restoring them.

- kettle-jem-template-20261025-001 - Duel performance regression guards: the
  Perf workflow compares each pull request, each push to main, and, on a
  schedule, the last release, and `rake duel` compares local changes, with
  the benchmarks in `duel/`.
- kettle-jem-template-20261214-001 - Templating now adds new template defaults to `patterns` and `license_eye.dependency_licenses` in `.structuredmerge/kettle-jem.yml`, keeps project-added items, and drops only items the template itself removed (tracked under `config_defaults` in `.structuredmerge/kettle-jem.lock`). Empty `.github/FUNDING.yml` platform values (`open_collective`, `ko_fi`, `liberapay`, `buy_me_a_coffee`) are filled from configured funding values; existing values are never overwritten.

### Changed

- [kc] kettle-jem/template: updated 58 project files since the last release:
  - code and tests (1)
  - configuration (2)
  - dependencies (17)
  - documentation (2)
  - other (11)
  - workflows (25)

- kettle-jem-template-20261206-001 - The modular templating Gemfile now admits `tree_sitter_language_pack` 2.x
  (default requirements `"< 3", ">= 1.16.2"`, was `"~> 1.16", ">= 1.16.2"`), so bundles resolve the TSLP 2.0 alef-generated native binding; TSLP 2.0 requires Ruby >= 3.3, so older Rubies keep resolving 1.x.
- kettle-jem-template-20261207-001 - Documented the changelog and release policy in `AGENTS.md`: user-facing changes require an `## [Unreleased]` entry in `CHANGELOG.md` in the same PR (added via `bundle exec kettle-changelog --add-unreleased-entry`, the only approved method), purely internal changes need no entry, and no release should be proposed or cut when `## [Unreleased]` is empty.
- kettle-jem-template-20261210-003 - Gated `.github/workflows/platforms.yml` pull requests (macOS and Windows) on branch names (`platforms/*`, `macos/*`, `windows/*`, `feature/release*`) or `Release ` PR titles — matching JRuby and TruffleRuby workflows — and documented the branch conventions in `CONTRIBUTING.md`.

- kettle-jem-template-20261212-003 - Update the generated Discord notifier workflow to pin sarisia/actions-status-discord v1.17.0.

- kettle-jem-template-20261215-001 - Default CI platforms to Linux for projects without a platform selection; macOS and Windows can be enabled in kettle-jem configuration.
- kettle-jem-template-20261216-002 - Duel performance regression guards are now enabled by default for `full`-profile gems (opt out with `workflows.duel: false`), seeding a starter `duel/boot_duel.rb` (`duel_process` using `code:` for Duel 0.4.0+) when no `duel/**/*_duel.rb` benchmarks exist yet; existing projects with custom `duel_process` benchmarks should rename `ruby:` to `code:` for Duel 0.4.0.

### Deprecated

### Removed

### Fixed

- kettle-jem-template-20261207-002 - Direct-sibling dependency blocks in generated `Gemfile`s indent the nomono bootstrap consistently with the enclosing `if` block; previously only its first line inherited indentation and the rest rendered flush-left, producing `Layout/IndentationConsistency` and `Layout/CommentIndentation` findings.

- kettle-jem-template-20261207-003 - Generated `gemfiles/modular/templating.gemfile` aligns the TSLP requirement branch with the project layout style (indented bodies, aligned `else`/`end`, no space inside hash braces).

- kettle-jem-template-20261207-004 - Generated `gemfiles/modular/style_local.gemfile` no longer ends its `local_gem_requirements` hash with a trailing comma (`Style/TrailingCommaInHashLiteral`).

- kettle-jem-template-20261207-005 - Generated `.simplecov` uses `SimpleCov::Configuration.method_defined?(:cover)`, satisfying RuboCop's `Style/ModuleMemberExistenceCheck`.

- kettle-jem-template-20261209-001 - Materialized every Ruby-series bucket and transitive modular gemfile referenced by static modular loaders (`gemfiles/modular/x_std_libs.gemfile`, `gemfiles/modular/rspec.gemfile`, `gemfiles/modular/runtime_heads.gemfile`, etc.), preventing Dependabot `dependency_file_not_found` errors on static `eval_gemfile` scans.

- kettle-jem-template-20261210-002 - Generated env-switched direct-sibling `eval_nomono_gems` wiring into `Appraisal.root.gemfile` (guarded by `!respond_to?(:generator_only)` so Appraisal2 skips it), allowing Bundler updates on `Appraisal.root.gemfile` to resolve unreleased sibling gems when `<FAMILY>_DEV` is set.

- kettle-jem-template-20261212-001 - License links in generated `LICENSE.md` and `README.md` percent-encode spaces in license file names (e.g. `Apache%20Software%20License%202.0.md`); raw spaces made the link target an invalid URI and crashed `rake yard` via `yard-relative_markdown_links`.

- kettle-jem-template-20261212-002 - The generated gemspec packages the RBS signature at `sig/<entrypoint_require>.rbs`, the path kettle-jem writes it to; gems whose name differs from their entrypoint (e.g. `ruby-openid` -> `openid`) no longer silently drop the signature from the package.

- kettle-jem-template-20261212-004 - Refresh the appraisal-root lockfile after templating changes direct sibling wiring so release tooling can find the locked nomono bootstrap gem.

- kettle-jem-template-20261212-005 - Generated `Appraisal.root.gemfile` now declares `gem "nomono"` outside the env-gated direct-sibling block (guarded by `!respond_to?(:generator_only)` and skipped below Ruby 3.2, nomono's own floor), so Bundler keeps nomono registry-locked in `Appraisal.root.gemfile.lock` across rewrites in every env while old-Ruby compatibility lanes can still bundle; previously the first plain-env `bundle` run dropped it and release bootstrap isolation failed with `Cannot isolate Gemfile bootstrap "nomono"`.

- kettle-jem-template-20261212-006 - Generated `Appraisal.root.gemfile` loads `gemfiles/modular/templating.gemfile` under plain Bundler (`bundle check`/`install`/`update`) when `K_JEM_TEMPLATING=true` or `STRUCTUREDMERGE_DEV` is set, not only inside `generator_only`, so unreleased StructuredMerge siblings resolve outside Appraisal generation.

- kettle-jem-template-20261213-001 - `.gitignore` no longer ignores the main `Gemfile.lock`: templating removes legacy `Gemfile.lock`, `/Gemfile.lock`, and `**/Gemfile.lock` rules, because the lockfile must be committed.

- kettle-jem-template-20261213-002 - Direct-sibling Gemfile wiring now covers sibling gems checked out in a directory with a different name (for example the `ruby-openid` gem in `ruby-openid2/`), passing nomono a `subdirs:` map, so the family `*_DEV` variable resolves them locally.

- kettle-jem-template-20261210-001 - Updated `.github/workflows/perf.yml` to pass HEAD's exact version-file Ruby (`steps.baseline.outputs.head_ruby`) to `setup-ruby-flash`, preventing Duel `c.ruby = :version_file` mismatches from floating minor caches or `mise.toml` task lines.

- kettle-jem-template-20261216-001 - `README.md` templating removes a stale duplicate `## 🦷 FLOSS Funding` section (with its dangling `OPENCOLLECTIVE-ORGANIZATIONS:END` marker and duplicate `[kettle-readme-backers]` reference) left by kettle-jem 8.0.0, and separates headings glued to a closing HTML tag so they are recognized.
- kettle-jem-template-20261217-001 - Copyright notices (`LICENSE.md` and related files) collapse author name aliases from kettle-jem's packaged defaults even when this project's `.structuredmerge/kettle-jem.yml` predates them, removing duplicate holder lines for the same person.
- kettle-jem-template-20261222-001 - `.gitignore` now ignores `Gemfile.local.lock` unanchored at any depth so local-path Bundler lockfiles in standalone gems and monorepo subgems are not accidentally committed.
- kettle-jem-template-20261223-001 - Ignore Combustion internal application test logs.

### Security

## [2.0.8] - 2026-12-06

- TAG: [v2.0.8][2.0.8t]
- COVERAGE: 99.04% -- 514/519 lines in 9 files
- BRANCH COVERAGE: 94.12% -- 176/187 branches in 9 files
- 60.32% documented

### Added

- `GemBench::Jersey#initialize` now accepts an optional `entry_point:` keyword argument (and `**_options` for forward compatibility) to specify which file inside the copied gem to require.

### Fixed

- Fixed `GemBench::Jersey#doff_and_don` raising `Errno::ENOENT` on gems with nested subdirectories under `lib/` by creating parent directories with `FileUtils.mkdir_p` ([#56](https://github.com/galtzo-floss/gem_bench/issues/56)).
- Fixed `GemBench::Jersey#doff_and_don` load-order and conditional-file failures by requiring the copied gem's entrypoint (`<gem_name>.rb` or dashed `<gem/name>.rb`) instead of blindly requiring every file in `lib/**/*.rb`, falling back to shallowest-first loading when no entrypoint exists ([#56](https://github.com/galtzo-floss/gem_bench/issues/56)).

## [2.0.7] - 2026-12-05

- TAG: [v2.0.7][2.0.7t]
- COVERAGE: 99.01% -- 499/504 lines in 9 files
- BRANCH COVERAGE: 91.43% -- 160/175 branches in 9 files
- 60.00% documented

### Changed

- [kc] kettle-jem/template: updated 55 project files since the last release:
  - code and tests (1)
  - configuration (1)
  - dependencies (19)
  - documentation (3)
  - other (8)
  - workflows (23)

- kettle-jem-template-20261203-002 - Updated `CODE_OF_CONDUCT.md` and README
  badges from Contributor Covenant 2.1 to Contributor Covenant 3.0.
- kettle-jem-template-20261203-004 - Development Gemfiles now pass
  `relative_paths: true` to `nomono` (`>= 1.1.20`) so sibling `Gemfile.lock`
  PATH remotes stay relative and checkout-independent.
- kettle-jem-template-20261203-006 - Trimmed generated `AGENTS.md` to ~4k
  characters by removing duplicate sections, a hardcoded local path, and
  IDE-specific tool names.
- kettle-jem-template-20261203-007 - Split non-Linux CI lanes (macOS and
  Windows) out of `.github/workflows/current.yml` into `.github/workflows/platforms.yml`
  (with `fail-fast: false` and `Jitujoshi71/soft-fail`) so macOS runner starvation does not turn the Current MRI badge red.

- kettle-jem-template-20261204-001 - Documented the `autoload` library-loading
  convention and the `kettle-jem`-managed `version.rb` `require_relative` exception in `AGENTS.md`.

- kettle-jem-template-20261204-002 - Gated the `AGENTS.md` `autoload` loading
  guidance on Ruby `>= 3.2` (and single-threaded CLIs), recommending eager `require_relative` (`require` on `< 1.9.2`) for multi-threaded `< 3.2` or TruffleRuby libraries.

### Removed

- kettle-jem-template-20261203-005 - Removed retired Tidelift funding links
  and badges; `SECURITY.md` now directs vulnerability reports to GitHub Private
  Vulnerability Reporting.

## [2.0.6] - 2026-11-17

- TAG: [v2.0.6][2.0.6t]
- COVERAGE: 99.01% -- 499/504 lines in 9 files
- BRANCH COVERAGE: 91.43% -- 160/175 branches in 9 files
- 60.00% documented

### Added

- kettle-jem-template-20260720-005 - README Support & Community links now
  include RubyForum.
- kettle-jem-template-20260726-001 - Projects now include YARD lint
  configuration and documentation dependencies so documentation issues fail
  before generated docs are refreshed.
- kettle-jem-template-20260727-001 - Spec harness documentation now lists the
  RSpec helpers provided by `kettle-test`.

- kettle-jem-template-20260913-001 - Templating now also surfaces a review
  entry in `dependency_conflicts.resolve` when a direct development
  dependency doesn't support one or more of this project's declared
  `engines:` and has no template-managed modular home (e.g. `sqlite3` on
  `jruby`). Review each entry and pick a resolution per the project's own
  engine support needs.

### Changed

- kettle-jem-template-20260716-002 - Gemspecs now ship fewer repository-only
  files, reducing package noise for downstream packagers.
- kettle-jem-template-20260720-002 - Development Gemfiles now use the released
  `tree_sitter_language_pack` gem 1.13.3 or newer by default.
- kettle-jem-template-20260725-002 - Version specs now use `anonymous_loader` to
  cover `version.rb` without redefining constants, or are removed when version
  specs are not managed for the project.
- kettle-jem-template-20260801-001 - Generated README gem dashboard links now
  use ClickGems instead of BestGems.

- kettle-jem-template-20260728-001 - Generated Ruby workflows now use clearer
  setup-ruby-flash planning and can prepare appraisal-only jobs without
  installing the main Gemfile bundle.

- [kc] kettle-jem/prepare: updated 45 project files:
  - configuration (2)
  - dependencies (43)
- [kc] kettle-jem/template: updated 51 project files:
  - code and tests (1)
  - dependencies (15)
  - documentation (1)
  - other (5)
  - workflows (29)

### Fixed

- kettle-jem-template-20260720-003 - StructuredMerge Git diff driver config now
  uses the installed `smorg-rb` driver command.
- kettle-jem-template-20260725-001 - Release pull request branches beginning
  with `feature/release` now run JRuby and TruffleRuby workflows.
- kettle-jem-template-20260726-002 - Generated version files now document their
  version namespace and constants, reducing warning-only YARD lint output.
- kettle-jem-template-20260726-003 - Coverage upload steps now treat Coveralls,
  QLTY, and Codecov as optional, so provider outages do not fail CI when local
  coverage thresholds still pass.
- kettle-jem-template-20260728-002 - Generated RuboCop configs now ignore the
  same `gemfiles/vendor/bundle` tree as `.gitignore`, so vendored dependency
  installs are not reported as project lint debt.
- kettle-jem-template-20260728-005 - VersionGem bootstrap now creates the
  missing canonical version spec when a project only has shim namespace version
  specs.
- kettle-jem-template-20260730-001 - Gemspec package file enumeration now runs
  relative to the gemspec directory, so release package contents stay correct
  even when the gemspec is loaded from another working directory.
- kettle-jem-template-20260801-002 - Generated RSpec helpers now normalize
  managed configuration block bindings structurally, preventing mixed block
  parameter names from producing invalid configuration after a merge.
- kettle-jem-template-20260801-003 - Generated project metadata and
  documentation now normalize configured underscore hostnames to valid
  hyphenated hostnames.
- kettle-jem-template-20260801-004 - Generated organization README logos now
  use GitHub's stable organization avatar endpoint instead of assuming a
  matching Galtzo-hosted asset exists.

- kettle-jem-template-20260728-003 - Generated dep-heads workflows now run
  TruffleRuby jobs with current RubyGems and Bundler, avoiding setup failures
  before the test suite starts.
- kettle-jem-template-20260728-004 - Generated dep-heads workflows now use the
  setup-ruby Bundler install path for direct appraisal Gemfiles, avoiding rv
  lockfile parser failures on Git and path dependencies.
- kettle-jem-template-20260802-001 - Devcontainer JSON files now merge as JSONC,
  preserving comments and trailing commas during template updates.

## [2.0.5] SEP.21.2024

- COVERAGE:  99.80% -- 495/496 lines in 9 files
- BRANCH COVERAGE:  94.35% -- 167/177 branches in 9 files
- 58.87% documented

### Added

- More specs
- More documentation
- 0.2% remaining to 100% test coverage (line)

### Fixed

- Documentation errors
- Minor improvements to logic and performance (a bit more idiomatic Ruby)

## [2.0.4] SEP.20.2024

- COVERAGE:  98.19% -- 488/497 lines in 9 files
- BRANCH COVERAGE:  88.95% -- 161/181 branches in 9 files
- 58.06% documented

### Added

- More documentation
- 1.81% remaining to 100% test coverage (line)
- Thread safety (removed `GemBench.roster`, which was effectively never used internally)
- Performance improvements
- Support for specifying arbitrary `:gemfile_path` in most class initializers

### Fixed

- Can now handle more variations of Ruby syntax in the Gemfile analyzer
- `require_relative` > `require` for internal files (except for `spec` => `lib`)
- Updated logic for version specified via git with branch, tag, ref (to match fixes to Bundler's behavior)
- Ambiguous naming of `GemBench::Jersey#primary_namespace` is split to:
  - `#doffed_primary_namespace`
  - `#donned_primary_namespace`

## [2.0.3] SEP.18.2024

### Added

- More documentation

### Fixed

- Typos in documentation
- Copyright years

## [2.0.2] SEP.17.2024

- COVERAGE:  82.15% -- 382/465 lines in 9 files
- BRANCH COVERAGE:  58.79% -- 97/165 branches in 9 files
- 51.72% documented

### Added

- CI for Ancient Rubies
  - Ruby 2.3
  - Ruby 2.4
  - Ruby 2.5
  - Ruby 2.6
- More & improved documentation

### Fixed

- Typo in URL in documentation
- Gemspec description & Summary

## [2.0.1] SEP.17.2024

- COVERAGE:  82.15% -- 382/465 lines in 9 files
- BRANCH COVERAGE:  58.08% -- 97/167 branches in 9 files
- 51.72% documented

### Added

- Ability to re-namespace and load copy of a gem alongside vanilla version for benchmarking via `GemBench::Jersey`
  - See: https://github.com/panorama-ed/memo_wise/pull/339
- Many more tests
- `kettle-soup-cover` for test coverage enforcement
- Better documentation
- Improved instructions for contributing

### Changed

- Improved `bin/checksums`

### Fixed

- Stopped swallowing `ArgumentError` in certain exceptional cases

## [2.0.0] SEP.25.2023

### Added

- Compatible with Bundler 2+
- Checksums for release
  - SHA-256
  - SHA-512
- Signed releases
- Add CODE_OF_CONDUCT.md
- Add SECURITY.md (Security policy)
- Github Actions

### Changed

- Dropped support for Ruby 2.0, 2.1, and 2.2
- `VERSION` constant now lives at `GemBench::Version::VERSION`, enhanced by `version_gem`
- Changelog updated to Keep-a-changelog format (going forward)

### Removed

- Removed Appraisals
- Removed Travis-CI

## [1.0.6] SEP.09.2018

- Documentation improvements
- Add Ruby 2.5 to build matrix

## [1.0.5] JUN.05.2017

- Allow github macro as an alternative to git within Gemfile for strict version constraint analysis

## [1.0.3] JUN.02.2017

- fixed accidental removal of loaded_gems in 1.0.2
- better documentation

## [1.0.2] JUN.02.2017

- version constraint checking, useful to add a spec enforcing Gemfile version constraints, by Peter Boling
  - Console use:
    - GemBench::StrictVersionRequirement.new({verbose: true})
  - Spec use:
```ruby
Rspec.describe("Gemfile") do
  it("has version constraint on every gem") do
    requirements = GemBench::StrictVersionRequirement.new({verbose: true})
    expect(requirements.list_missing_version_constraints).to(be_empty)
  end
end
```

## [1.0.1] MAR.25.2017

- fixed a typo that prevented Gemfile comparison by mobilutz

## [1.0.0] FEB.26.2017

- New feature: scan all code (except for test/spec/feature code) in all loaded gems for a given regex:
  - puts GemBench.find(look_for_regex: /HERE BE DRAGONS/).starters.map {|gem| "#{gem.name} has DRAGONS at #{gem.stats}" }.join("\n")
- Added basic specs
- More Documentation
- added back git dependency to gemspec (pulled in latest Gem scaffolding from Bundler :/)

## [0.0.8] JAN.16.2014

- Corrected issues with 0.0.7 release.
- More Documentation
- removed git dependency from gemspec

## [0.0.7] DEC.23.2013 (Yanked immediately)

- Attempt to fix failure on encoding problem, with a rescue fallback (Issue #1) by Peter Boling
- Readme / Documentation improvements by John Bachir
- Runtime output improvements by John Bachir

## [0.0.6] AUG.29.2013

- Added license to gemspec by Peter Boling
- No longer altering Ruby load path - Let the gem manager do that by Peter Boling

## [0.0.5] AUG.28.2013

- Encode as UTF-8 prior to comparison by Peter Boling

## [0.0.4] APR.06.2013

- Expanded exclusion list by Peter Boling

## [0.0.3] APR.06.2013

- Late night coding needs more coffee by Peter Boling

## [0.0.2] APR.06.2013

- Works against 265 dependency Gemfile by Peter Boling
- Added ability to evaluate a Gemfile by Peter Boling

## [0.0.1] APR.05.2013

- Initial release by Peter Boling

[Unreleased]: https://github.com/galtzo-floss/gem_bench/compare/v2.0.8...HEAD
[2.0.8]: https://github.com/galtzo-floss/gem_bench/compare/v2.0.7...v2.0.8
[2.0.8t]: https://github.com/galtzo-floss/gem_bench/releases/tag/v2.0.8
[2.0.7]: https://github.com/galtzo-floss/gem_bench/compare/v2.0.6...v2.0.7
[2.0.7t]: https://github.com/galtzo-floss/gem_bench/releases/tag/v2.0.7
[2.0.6]: https://github.com/galtzo-floss/gem_bench/compare/v2.0.5...v2.0.6
[2.0.6t]: https://github.com/galtzo-floss/gem_bench/releases/tag/v2.0.6
