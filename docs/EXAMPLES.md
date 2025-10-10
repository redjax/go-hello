# Example Release Workflow

This document shows real examples of how the release process works.

## Scenario 1: Feature Release (Minor Bump)

**Starting version:** `v0.1.0`

### Step 1: Create a feature branch
```bash
git checkout -b feat/user-auth
```

### Step 2: Make changes and commit
```bash
# Add your feature code
git add .
git commit -m "feat(auth): Add user authentication system"
```

### Step 3: Create PR and merge to main
```bash
git push origin feat/user-auth
# Create PR on GitHub and merge
```

### Step 4: Automatic release happens
- CI detects `feat:` commit
- Bumps version: `v0.1.0` → `v0.2.0`
- Creates tag `v0.2.0`
- Runs GoReleaser
- Publishes release on GitHub

**Result:** New release `v0.2.0` with changelog:
```markdown
## Features
- feat(auth): Add user authentication system
```

---

## Scenario 2: Bug Fix Release (Patch Bump)

**Starting version:** `v0.2.0`

### Step 1: Create a fix branch
```bash
git checkout -b fix/login-bug
```

### Step 2: Fix the bug and commit
```bash
# Fix the bug
git add .
git commit -m "fix(auth): Fix password validation edge case"
```

### Step 3: Merge to main
```bash
git push origin fix/login-bug
# Create PR and merge
```

### Step 4: Automatic release
- CI detects `fix:` commit
- Bumps version: `v0.2.0` → `v0.2.1`
- Creates tag `v0.2.1`
- Runs GoReleaser

**Result:** New release `v0.2.1` with changelog:
```markdown
## Bug Fixes
- fix(auth): Fix password validation edge case
```

---

## Scenario 3: Documentation Update (No Release)

**Starting version:** `v0.2.1`

### Commits:
```bash
git commit -m "docs(readme): Update installation instructions"
git commit -m "chore(deps): Update Go modules"
```

### Result:
- CI runs but **skips release**
- No version bump
- No tag created
- ⏭️ Output: "No feat: or fix: commits found. Skipping release."

**Important:** These commits will be included in the **next** release triggered by a `feat:` or `fix:` commit.

---

## Scenario 4: Multiple Commits (Mixed Types)

## Scenario 4: Multiple Commits (Mixed Types)

**Starting version:** `v0.2.1`

### Commits in PR:
```bash
git commit -m "feat(api): Add REST API endpoints"
git commit -m "fix(config): Handle missing config gracefully"
git commit -m "docs(api): Add API documentation"
git commit -m "chore(deps): Update dependencies"
```

### Automatic release
- CI finds `feat:` commit (highest priority)
- Bumps version: `v0.2.1` → `v0.3.0` (minor bump)
- Creates tag `v0.3.0`
- **All commits included in changelog**, even docs and chore

**Result:** New release `v0.3.0` with grouped changelog:
```markdown
## Features
- feat(api): Add REST API endpoints

## Bug Fixes
- fix(config): Handle missing config gracefully

## Documentation
- docs(api): Add API documentation

## Other Changes
- chore(deps): Update dependencies
```

**Key Point:** When you have `feat:` or `fix:` commits, ALL commits in that merge are included in the changelog, even if they wouldn't trigger a release on their own.

**Starting version:** `v0.3.0`

### Option A: GitHub UI

1. Go to **Actions** → **Release** workflow
2. Click **Run workflow**
3. Enter `v1.0.0`
4. Click **Run workflow**

### Option B: Git Tag

```bash
# Create and push major version tag
git tag v1.0.0 -m "Release v1.0.0 - First stable release"
git push origin v1.0.0
```

### Automatic release
- CI detects manual version or tag
- Uses version: `v1.0.0`
- Runs GoReleaser

**Result:** New release `v1.0.0` with all commits since `v0.3.0`

---

## Scenario 6: Hotfix on Release Branch

**Current main:** `v1.0.0`

### Step 1: Create hotfix from tag
```bash
git checkout -b hotfix/1.0.1 v1.0.0
```

### Step 2: Apply fix
```bash
# Fix critical bug
git commit -m "fix(critical): Fix security vulnerability"
```

### Step 3: Manual release
```bash
# Push branch
git push origin hotfix/1.0.1

# Create tag
git tag v1.0.1 -m "Hotfix v1.0.1"
git push origin v1.0.1
```

### Step 4: Merge back to main
```bash
git checkout main
git merge hotfix/1.0.1
git push origin main
```

**Result:** Release `v1.0.1` with security fix

---

## Testing Without Publishing

You can test GoReleaser locally before pushing:

```bash
# Install GoReleaser
go install github.com/goreleaser/goreleaser/v2@latest

# Create a test tag
git tag v0.0.1-test

# Run in snapshot mode (doesn't publish)
goreleaser release --snapshot --clean

# Check built artifacts
ls dist/

# Clean up test tag
git tag -d v0.0.1-test
```

---

## Version Bump Summary

| Commit Type | Example | Version Bump | Release Created? |
|-------------|---------|--------------|------------------|
| `feat:` | `feat(api): New endpoint` | `v0.1.0` → `v0.2.0` | ✅ Yes |
| `fix:` | `fix(bug): Fix crash` | `v0.1.0` → `v0.1.1` | ✅ Yes |
| `chore:` | `chore(deps): Update` | None | ⏭️ No |
| `docs:` | `docs(readme): Update` | None | ⏭️ No |
| `refactor:` | `refactor(db): Optimize` | None | ⏭️ No |
| `ci:` | `ci(actions): Update` | None | ⏭️ No |
| Manual/Tag | `git tag v2.0.0` | Any version | ✅ Yes |

---

## Tips

1. **Squash merge PRs** for clean single commits
2. **Write good commit messages** - they become your changelog
3. **Use `feat:` or `fix:`** when you want to trigger a release
4. **Combine commit types** - Include docs/chore with feat/fix in the same PR
5. **Test locally** with `--snapshot` before merging
6. **Use scopes** in commits for better organization (e.g., `feat(api):`)
7. **Review the release** on GitHub after it's published
8. **Don't worry about non-release commits** - They'll be included in the next release
