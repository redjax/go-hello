# Quick Reference Card

## When Does a Release Happen?

| Scenario | Release? | Version Change |
|----------|----------|----------------|
| Merge PR with `feat:` commit | YES | Minor (v0.x.0) |
| Merge PR with `fix:` commit | YES | Patch (v0.0.x) |
| Merge PR with `docs:` commit only | NO | None |
| Merge PR with `chore:` commit only | NO | None |
| Merge PR with `refactor:` commit only | NO | None |
| Merge PR with `ci:` commit only | NO | None |
| Push tag `v*.*.*` | YES | Tag version |
| Manually trigger workflow | YES | Specified or auto |

## Commit Message Format

```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

### Examples

```bash
# Triggers MINOR release (v0.1.0 → v0.2.0)
git commit -m "feat(auth): Add OAuth authentication"

# Triggers PATCH release (v0.1.0 → v0.1.1)
git commit -m "fix(login): Fix password validation bug"

# NO release
git commit -m "docs(readme): Update installation guide"
git commit -m "chore(deps): Update Go modules"
git commit -m "refactor(api): Improve error handling"
git commit -m "ci(actions): Update workflow"
```

## Creating a Release

### Automatic (feat/fix)
```bash
# 1. Create branch
git checkout -b feat/new-feature

# 2. Make changes
# ... code changes ...

# 3. Commit with feat: or fix:
git commit -m "feat(api): Add new endpoint"

# 4. Push and create PR
git push origin feat/new-feature

# 5. Merge PR → Release happens automatically
```

### Manual (major version)
```bash
# Option 1: Via GitHub UI
# Actions → Release → Run workflow → Enter v2.0.0

# Option 2: Via Git tag
git tag v2.0.0 -m "Major release v2.0.0"
git push origin v2.0.0
```

## Testing Locally

```bash
# Install GoReleaser
go install github.com/goreleaser/goreleaser/v2@latest

# Test build without publishing
goreleaser release --snapshot --clean

# Check outputs
ls dist/
```

## Troubleshooting

### "No release created"
- Expected if commits are only docs/chore/refactor/ci
- Include a `feat:` or `fix:` commit to trigger release

### "Tag already exists"
- Workflow skips if tag exists
- Delete tag: `git tag -d v0.1.0 && git push origin :refs/tags/v0.1.0`

### "Wrong version bump"
- Check commit messages use `feat:` (not `feature:`)
- Check commit messages use `fix:` (not `bugfix:`)

## File Locations

```
.github/workflows/
├── release.yml        # Main release workflow (optimized)
└── validate-pr.yml    # PR title validation

docs/
├── EXAMPLES.md            # Real-world examples
├── QUICK_REFERENCE.md     # This file
└── WORKFLOW_OPTIMIZATION.md  # Performance details

.goreleaser.yaml       # GoReleaser config
```

## Links

- [Workflow Optimization Details](./WORKFLOW_OPTIMIZATION.md)
- [Examples](./EXAMPLES.md)
- [GoReleaser Docs](https://goreleaser.com/)
- [Conventional Commits](https://www.conventionalcommits.org/)

## Common Workflows

### Add feature with docs
```bash
git commit -m "feat(api): Add user API"
git commit -m "docs(api): Document user API endpoints"
# Result: v0.1.0 → v0.2.0 (both in changelog)
```

### Fix bug with tests
```bash
git commit -m "fix(auth): Fix token expiration"
git commit -m "test(auth): Add token expiration tests"
# Result: v0.1.0 → v0.1.1 (fix in changelog, test excluded)
```

### Update deps only
```bash
git commit -m "chore(deps): Update all dependencies"
# Result: No release (included in next feat/fix release)
```

### Update CI workflow
```bash
git commit -m "ci(workflows): Optimize release workflow"
# Result: No release
```

### Major release
```bash
# When ready for v1.0.0, v2.0.0, etc.
git tag v1.0.0 -m "First stable release"
git push origin v1.0.0
# Result: v1.0.0 release
```

## CI Workflow Summary

```
Push to main
    ↓
check-commits job
    ↓
Check commit message
    ↓
    ├─ feat: or fix: found → should_release=true
    │       ↓
    │   release job runs
    │   • Install Go
    │   • Install svu
    │   • Calculate version
    │   • Run GoReleaser
    │
    └─ Other commit types → should_release=false
            ↓
        Workflow stops here
        • No Go installation
        • No svu installation
        • No GoReleaser
```

## Best Practices

1. Use `feat:` for new features (minor bump)
2. Use `fix:` for bug fixes (patch bump)
3. Use `docs:`, `chore:`, `ci:` for non-release changes
4. Combine commit types in PRs when appropriate
5. Test locally with `goreleaser --snapshot` before merging
6. Use conventional commit format consistently
7. Monitor GitHub Actions for workflow efficiency
