# GoReleaser

Prototype repository for [GoReleaser](https://github.com/goreleaser/goreleaser).

## Overview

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

## Links

- [GoReleaser Github](https://github.com/goreleaser/goreleaser)
- [GoReleaser home](https://goreleaser.com)
- [GoReleaser Docs](https://goreleaser.com/customization/)
  - [GoReleaser install docs](https://goreleaser.com/install/)
  - [GoReleaser quickstart guide](https://goreleaser.com/quick-start/)
  - [GoReleaser customize release YAML](https://goreleaser.com/customization/)
