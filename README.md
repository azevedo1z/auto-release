# auto-release

Two GitHub Actions that turn a merge into a release, with no person choosing the version and no AI.

- **`azevedo1z/auto-release`** reads the [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) since the last tag, writes the next version, pushes the release commit and its tag, and starts your release workflow.
- **`azevedo1z/auto-release/release-notes`** writes the release notes of a tag from the same commits.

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
| `version-file` | required | `pubspec` writes `version: X.Y.Z+N` in `pubspec.yaml` and raises `N` when there is one. `gradle` writes `versionName` and raises `versionCode` in `app/build.gradle.kts`. |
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
