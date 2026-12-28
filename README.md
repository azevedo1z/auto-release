<h1 align="center">
  <img src="branding/logo.svg" width="160" alt="auto-release: a steampunk robot head between two wrenches">
  <br>
  auto-release
</h1>

<p align="center">
  Two GitHub Actions that turn a merge into a release: the commits choose the version, with no person picking it and no AI.
</p>

<p align="center">
  <a href="https://github.com/azevedo1z/auto-release/actions/workflows/ci.yml"><img src="https://github.com/azevedo1z/auto-release/actions/workflows/ci.yml/badge.svg" alt="CI"/></a>
  <img src="https://img.shields.io/badge/GitHub%20Actions-composite-2088FF?logo=githubactions&logoColor=white" alt="GitHub Actions: composite"/>
  <img src="https://img.shields.io/badge/Conventional%20Commits-1.0.0-FE5196?logo=conventionalcommits&logoColor=white" alt="Conventional Commits 1.0.0"/>
  <img src="https://img.shields.io/badge/Bash-scripts-4EAA25?logo=gnubash&logoColor=white" alt="Bash scripts"/>
  <img src="https://img.shields.io/badge/License-MIT-yellow" alt="License: MIT"/>
</p>

---

- **`azevedo1z/auto-release`** reads the [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) since the last tag, writes the next version, pushes the release commit and its tag, and starts your release workflow.
- **`azevedo1z/auto-release/release-notes`** writes the release notes of a tag from the same commits.

## Table of contents

- [Why auto-release](#why-auto-release)
- [How it works](#how-it-works)
- [The version rule](#the-version-rule)
- [Releasing on every merge](#releasing-on-every-merge)
- [Release notes](#release-notes)
- [Security](#security)
- [Development](#development)
- [License](#license)

## Why auto-release

- **The history decides.** The same commits always give the same version, so a release needs no meeting, no label and no manual bump.
- **Nothing to install.** Both actions are composite actions made of three Bash scripts; they need only Git and the `gh` CLI already on GitHub runners.
- **Small enough to read.** You can audit everything that runs with write access to your repository in a few minutes.
- **Quiet when there is nothing to ship.** A merge of only `docs`, `chore` or `ci` commits releases nothing.

## How it works

<p align="center">
  <img src="branding/how-it-works.svg" alt="A merge to the branch makes auto-release read the commits since the last tag. Without a feat, fix, perf or breaking commit, nothing is released. With one, it writes the next version, pushes the chore(release) commit and its tag, and starts the release workflow on the tag, where release-notes writes the notes." width="860"/>
</p>

## The version rule

The commits since the last tag choose the bump, and the strongest one wins:

| Commit | Bump |
| --- | --- |
| `type!: ...` or a `BREAKING CHANGE:` footer | major |
| `feat: ...` | minor |
| `fix: ...` or `perf: ...` | patch |
| anything else (`docs`, `chore`, `ci`, `refactor`, ...) | none, so nothing is released |

Merge commits are ignored; the commits they bring in count. A `0.x` version follows the same rule, so a breaking change takes it to `1.0.0`.

## Releasing on every merge

```yaml
name: Auto release

on:
  push:
    branches: [master]

permissions:
  contents: write
  actions: write

concurrency:
  group: auto-release

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@<commit>
        with:
          fetch-depth: 0
      # Run the tests here: the tag is pushed by the next step.
      - uses: azevedo1z/auto-release@<commit>
        with:
          version-file: pubspec
```

| Input | Default | Meaning |
| --- | --- | --- |
| `version-file` | required | `pubspec` writes `version: X.Y.Z+N` in `pubspec.yaml` and raises `N` when there is one. `gradle` writes `versionName` and raises `versionCode` in `app/build.gradle.kts`. `msbuild` writes `<Version>` in `Directory.Build.props`, for .NET. |
| `tag-prefix` | `v` | Text before the version in the tag name. Use `''` for tags like `1.6.0`. |
| `release-workflow` | `release.yml` | Workflow started on the new tag. |
| `branch` | the default branch | Branch that receives the release commit. |
| `token` | the workflow token | Token that pushes and starts the release workflow. |

The output `version` is empty when nothing was released.

What the repository needs:

- `fetch-depth: 0` on the checkout, so the tags and the commits since the last one are there.
- At least one tag `<prefix>X.Y.Z` reachable from the branch. The first release is made by hand.
- A release workflow with a `workflow_dispatch` trigger. A tag pushed with the workflow token [starts no workflow](https://docs.github.com/en/actions/security-for-github-actions/security-guides/automatic-token-authentication#using-the-github_token-in-a-workflow), so the action starts it on the tag; for the same reason the release commit never starts this workflow again.
- A branch the workflow token may push to.

When the checked-out commit is no longer the tip of the branch, the action releases nothing and leaves the release to the run of the newest commit.

## Release notes

```yaml
- id: notes
  uses: azevedo1z/auto-release/release-notes@<commit>
- run: gh release create "$GITHUB_REF_NAME" --notes-file "$NOTES" --verify-tag
  env:
    NOTES: ${{ steps.notes.outputs.path }}
    GH_TOKEN: ${{ github.token }}
```

For the commits `feat: filter runs by branch`, `fix(diff)!: drop the legacy parser` and `docs: explain the token scopes` after `v1.2.0`, the notes of `v2.0.0` are:

```markdown
## Features

- filter runs by branch

## Fixes

- **Breaking:** drop the legacy parser

## Other changes

- explain the token scopes

**Full diff:** https://github.com/owner/repo/compare/v1.2.0...v2.0.0
```

The notes group the commit subjects since the previous tag under Features, Fixes and Other changes, mark breaking changes, leave out `chore(release)` commits and end with a link to the full diff. The input `tag` defaults to the ref that started the workflow, and `footer` adds a closing paragraph. The checkout needs `fetch-depth: 0`.

## Security

- Pin both actions by commit, not by tag: this code runs with write access to your repository.
- Commit messages are read by `git log` inside the scripts and never expanded into a workflow expression.
- The actions take no secrets. The token is used only for `git push` and `gh workflow run`.

## Development

```bash
bash test/run.sh
shellcheck --external-sources scripts/*.sh test/*.sh
```

The tests build throwaway Git repositories, so they need only Bash and Git.

## License

[MIT](LICENSE)
