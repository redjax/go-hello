# GoReleaser Example <!-- omit in toc -->

Prototype repository demonstrating automated releases with [GoReleaser](https://github.com/goreleaser/goreleaser) and semantic versioning.

## Table of Contents <!-- omit in toc -->

- [Overview](#overview)
- [Releases](#releases)
  - [How it Works](#how-it-works)
    - [Automatic Releases (Patch/Minor)](#automatic-releases-patchminor)
    - [Manual Major Releases](#manual-major-releases)
      - [Option 1: GitHub UI (Recommended)](#option-1-github-ui-recommended)
      - [Option 2: Git Tag](#option-2-git-tag)
  - [Conventional Commit Format](#conventional-commit-format)
    - [Commit Types](#commit-types)
    - [Examples](#examples)
  - [Release Workflow Triggers](#release-workflow-triggers)
  - [What Gets Released](#what-gets-released)
  - [Initial Setup (First Release)](#initial-setup-first-release)
  - [Changelog Example](#changelog-example)
  - [Testing the Workflow Locally](#testing-the-workflow-locally)
  - [Troubleshooting](#troubleshooting)
    - [Release didn't trigger](#release-didnt-trigger)
    - [Wrong version bump](#wrong-version-bump)
    - [Manual release failed](#manual-release-failed)
  - [Best Practices](#best-practices)
  - [Release Workflow Diagram](#release-workflow-diagram)
    - [Manual Release Flow](#manual-release-flow)
    - [Decision Tree](#decision-tree)
  - [Commit Type Priority](#commit-type-priority)
  - [What Gets Included in Changelog?](#what-gets-included-in-changelog)
  - [Example Timeline](#example-timeline)
- [Links](#links)

## Overview

- Important notes
  - GoReleaser is a release tool, *not* a version bumping tool.
    - It expects you to already have a tag.
    - It does not automatically bump version numbers or create tags.
    - You should use a tool like [`semantic-release`](https://github.com/semantic-release/semantic-release) or [`svu`](https://github.com/caarlos0/svu) for bumping versions.
- Initialize `goreleaser` with `goreleaser init`
  - This creates a `.goreleaser.yml` file at the root of your repository
- Test by creating a "local only" release with `goreleaser release --snapshot --clean`
- If you [customize the GoReleaser `.goreleaser.yaml`] file, make sure to run `goreleaser check` after to ensure it's valid
- You can use environment variables to control the release, i.e.:
  - `GOOS="linux" GOARCH="arm64" goreleaser build --single-target`
- To release to Github, you need a [Github access token](https://github.com/settings/tokens/new?scopes=repo,write:packages) with minimum `write:packages` permissions.
  - Create a tag with `git tag -a v0.1.0 -m "First release"` and push it with `git push origin v0.1.0`
  - You can also create a release without a tag and without publishing based on the latest commit by using the `--snapshot` tag.
- You can check that you have every tool needed for the current `goreleaser` configuration by using `goreleaser healthcheck`.
- `goreleaser` can also do a "build-only mode", which can be useful, for example, in a pipeline to ensure the project builds without actually creating a release.

## Releases

The release process is **fully automated** with support for:
- ✅ **Automatic patch/minor releases** when PRs are merged to `main`
- ✅ **Manual major releases** via GitHub UI or Git tags
- ✅ **Conventional commits** for automatic version bumping
- ✅ **Grouped changelogs** by commit type
- ✅ **Optimized CI/CD** - Skips expensive operations for non-releasable commits

**Performance Note:** The workflow intelligently checks commit messages first. Non-releasable commits (ci, docs, chore) complete in ~10 seconds without downloading Go or installing tools, saving ~90% of CI time compared to always running the full release job.

### How it Works

#### Automatic Releases (Patch/Minor)

When you merge a PR into `main` (or push directly), the CI pipeline:

1. **Checks the commit message** (fast, ~10 seconds):
   - `feat(xyz): ...` → Proceeds to step 2 ✅
   - `fix(xyz): ...` → Proceeds to step 2 ✅
   - `chore(xyz): ...`, `docs(xyz): ...`, `ci(xyz): ...`, etc. → **Stops here** ⏭️
   
2. **Analyzes commits** since the last release (only if step 1 passed):
   - `feat:` commits → **Minor version bump** (v0.1.0 → v0.2.0)
   - `fix:` commits → **Patch version bump** (v0.0.1 → v0.0.2)

3. **Creates a Git tag** (e.g., `v0.1.0`)

4. **Runs GoReleaser** to:
   - Build binaries for Linux, Windows, macOS
   - Create archives (tar.gz/zip)
   - Generate changelog
   - Publish GitHub release

**Important:** Only `feat:` and `fix:` commits trigger automatic releases. Other commit types (docs, chore, refactor, ci) will NOT create a new release and will skip the expensive CI operations (Go installation, svu, GoReleaser).

#### Manual Major Releases

You have **two options** for major releases:

##### Option 1: GitHub UI (Recommended)

1. Go to **Actions** tab in GitHub
2. Select **Release** workflow
3. Click **Run workflow**
4. Enter version (e.g., `v2.0.0`)
5. Click **Run workflow**

##### Option 2: Git Tag

```bash
# Create and push a major version tag
git tag v2.0.0
git push origin v2.0.0
```

The pipeline will detect the tag and create the release automatically.

### Conventional Commit Format

We use [Conventional Commits](https://www.conventionalcommits.org/) to automate versioning:

#### Commit Types

| Type | Description | Version Bump | Included in Changelog |
|------|-------------|--------------|----------------------|
| `feat(scope): ...` | New feature | **Minor** ✅ | ✅ Features |
| `fix(scope): ...` | Bug fix | **Patch** ✅ | ✅ Bug Fixes |
| `refactor(scope): ...` | Code refactoring | None ⏭️ | ✅ (if part of release) |
| `docs(scope): ...` | Documentation | None ⏭️ | ✅ (if part of release) |
| `repo(scope): ...` | Repository changes | None ⏭️ | ✅ (if part of release) |
| `chore(scope): ...` | Maintenance | None ⏭️ | ✅ (if part of release) |
| `test(scope): ...` | Tests | None ⏭️ | ❌ (excluded) |
| `ci(scope): ...` | CI/CD changes | None ⏭️ | ❌ (excluded) |

**Note:** Only `feat:` and `fix:` commits trigger releases. Other types are included in the changelog if they're part of a release triggered by `feat:` or `fix:` commits.

#### Examples

```bash
# Feature (minor bump: v0.1.0 → v0.2.0)
git commit -m "feat(api): Add user authentication"

# Bug fix (patch bump: v0.1.0 → v0.1.1)
git commit -m "fix(login): Fix password validation"

# Refactor (NO release)
git commit -m "refactor(database): Optimize query performance"

# Documentation (NO release)
git commit -m "docs(readme): Add installation instructions"

# Chore (NO release)
git commit -m "chore(deps): Update dependencies"

# CI changes (NO release)
git commit -m "ci(actions): Update workflow"
```

**Important:** If you want documentation or chore changes to be released, include them in the same PR with a `feat:` or `fix:` commit, and they'll be part of that release's changelog.

### Release Workflow Triggers

The release workflow runs on:

1. **Push to `main`** → Auto-detects version bump
2. **Manual trigger** → Specify version or auto-detect
3. **Tag push** (e.g., `v1.0.0`) → Uses the tag version

### What Gets Released

GoReleaser builds and packages:

- **Linux** (amd64, arm64)
- **macOS** (amd64, arm64)
- **Windows** (amd64)

Artifacts include:
- Binary executables
- Archives (`.tar.gz` for Linux/macOS, `.zip` for Windows)
- Checksums
- Auto-generated changelog

### Initial Setup (First Release)

If this is your first release and no tags exist:

```bash
# Create initial tag
git tag v0.0.1
git push origin v0.0.1
```

Or let the first PR to `main` create `v0.0.1` automatically.

### Changelog Example

The generated changelog groups commits by type:

```markdown
## Features
- feat(api): Add user authentication
- feat(cli): Add verbose logging flag

## Bug Fixes
- fix(login): Fix password validation
- fix(config): Handle missing config file

## Refactoring
- refactor(database): Optimize query performance

## Documentation
- docs(readme): Add installation instructions
```

### Testing the Workflow Locally

You can test GoReleaser locally without creating a release:

```bash
# Install GoReleaser
go install github.com/goreleaser/goreleaser/v2@latest

# Test the build (snapshot mode, no release)
goreleaser release --snapshot --clean

# Check the dist/ folder for built binaries
ls dist/
```

### Troubleshooting

#### Release didn't trigger
- Check that you pushed to `main` branch
- Verify commits follow conventional commit format
- Check GitHub Actions logs for errors

#### Wrong version bump
- Ensure commits use correct prefixes (`feat:` for minor, others for patch)
- Review commit history: `git log --oneline`

#### Manual release failed
- Verify the tag doesn't already exist: `git tag -l`
- Check GitHub Actions permissions (needs `contents: write`)

### Best Practices

1. **Always use conventional commits** for automatic versioning
2. **Squash merge PRs** to keep clean commit history
3. **Write descriptive commit messages** with proper scope
4. **Test locally** with `goreleaser --snapshot` before merging
5. **Review changelog** in the generated release

### Release Workflow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                    Merge to Main Branch                         │
└────────────────────┬────────────────────────────────────────────┘
                     │
                     ▼
        ┌────────────────────────┐
        │  Analyze Commits       │
        │  Since Last Tag        │
        └────────┬───────────────┘
                 │
                 ▼
     ┌───────────────────────┐
     │  Check Commit Types   │
     └───────┬───────────────┘
             │
    ─────────┼─────────────────────────
    │        │                │        │
    ▼        ▼                ▼        ▼
┌───────┐ ┌─────┐         ┌──────┐ ┌─────────┐
│ feat: │ │fix: │         │docs: │ │ chore:  │
│       │ │     │         │      │ │refactor:│
└───┬───┘ └──┬──┘         └───┬──┘ └────┬────┘
    │        │                │         │
    │        │                │         │
    ▼        ▼                ▼         ▼
┌───────┐ ┌──────┐         ┌───────────────┐
│ Minor │ │Patch │         │  NO RELEASE   │
│ Bump  │ │ Bump │         │   ⏭️ Skip     │
│v0.2.0 │ │v0.1.1│         └───────────────┘
└───┬───┘ └──┬───┘
    │        │
    └────┬───┘
         │
         ▼
    ┌─────────────┐
    │ Create Tag  │
    │  & Push     │
    └──────┬──────┘
           │
           ▼
    ┌──────────────┐
    │ GoReleaser   │
    │  Triggered   │
    └──────┬───────┘
           │
           ▼
    ┌────────────────────────┐
    │  Build Multi-Platform  │
    │  • Linux (x86_64, ARM) │
    │  • macOS (x86_64, ARM) │
    │  • Windows (x86_64)    │
    └────────┬───────────────┘
             │
             ▼
    ┌────────────────────┐
    │ Generate Changelog │
    │  (Grouped by Type) │
    └────────┬───────────┘
             │
             ▼
    ┌─────────────────────┐
    │ Create GitHub       │
    │ Release + Artifacts │
    └─────────────────────┘
```

#### Manual Release Flow

```
┌─────────────────────────────────────────────┐
│         Trigger Manual Release              │
│  • GitHub UI (workflow_dispatch)            │
│  • Git tag push (git tag v2.0.0)            │
└────────────────┬────────────────────────────┘
                 │
                 ▼
        ┌────────────────┐
        │  Use Specified │
        │    Version     │
        └────────┬───────┘
                 │
                 ▼
        ┌────────────────┐
        │  Create Tag    │
        │  (if needed)   │
        └────────┬───────┘
                 │
                 ▼
        ┌────────────────┐
        │  GoReleaser    │
        │   Triggered    │
        └────────┬───────┘
                 │
                 ▼
        ┌────────────────┐
        │  Full Release  │
        │    Process     │
        └────────────────┘
```

#### Decision Tree

```
Is this a tag push?
├─ YES → Use tag version → Release
│
└─ NO → Is manual version specified?
        ├─ YES → Use manual version → Release
        │
        └─ NO → Check commits since last tag
                ├─ Has feat: → Minor bump → Release
                │
                ├─ Has fix: → Patch bump → Release
                │
                └─ Neither → Skip release ⏭️
```

### Commit Type Priority

When multiple commit types exist in a merge:

```
Priority Order (Highest to Lowest):
1. feat:      → Minor bump (v0.x.0)
2. fix:       → Patch bump (v0.0.x)
3. others     → No release

Example: If you have both feat: and fix:
  Result: Minor bump (feat: takes priority)
```

### What Gets Included in Changelog?

```
Release Triggered by feat: or fix:
├─ Include in Changelog:
│  ├─ ✅ feat: commits
│  ├─ ✅ fix: commits
│  ├─ ✅ refactor: commits
│  ├─ ✅ docs: commits
│  ├─ ✅ repo: commits
│  └─ ✅ chore: commits
│
└─ Exclude from Changelog:
   ├─ ❌ test: commits
   ├─ ❌ ci: commits
   └─ ❌ Merge commits
```

### Example Timeline

```
Time  │ Commit              │ Action        │ Version
──────┼─────────────────────┼───────────────┼─────────
Day 1 │ Initial tag         │ Manual        │ v0.0.1
      │                     │               │
Day 2 │ docs: Add README    │ No release    │ v0.0.1
      │                     │               │
Day 3 │ chore: Update deps  │ No release    │ v0.0.1
      │                     │               │
Day 4 │ fix: Fix bug        │ Auto release  │ v0.0.2
      │ (includes Day 2,3)  │ (patch)       │
      │                     │               │
Day 5 │ feat: New feature   │ Auto release  │ v0.1.0
      │                     │ (minor)       │
      │                     │               │
Day 6 │ refactor: Code      │ No release    │ v0.1.0
      │                     │               │
Day 7 │ fix: Another fix    │ Auto release  │ v0.1.1
      │ (includes Day 6)    │ (patch)       │
```

Notice how non-releasing commits (Day 2, 3, 6) get included in the **next** release triggered by a `feat:` or `fix:` commit.


## Links

- [GoReleaser Github](https://github.com/goreleaser/goreleaser)
- [GoReleaser home](https://goreleaser.com)
- [GoReleaser Docs](https://goreleaser.com/customization/)
  - [GoReleaser install docs](https://goreleaser.com/install/)
  - [GoReleaser quickstart guide](https://goreleaser.com/quick-start/)
  - [GoReleaser customize release YAML](https://goreleaser.com/customization/)
- [svu - Semantic Version Util](https://github.com/caarlos0/svu)
- [Conventional Commits](https://www.conventionalcommits.org/)
