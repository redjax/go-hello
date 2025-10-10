if ( Get-Command goreleaser -ErrorAction SilentlyContinue ) {
    Write-Host "GoReleaser is already installed"
    exit 0
}

if ( Get-Command "go" -ErrorAction SilentlyContinue ) {
    Write-Host "Installing GoReleaser with Go"

    go install github.com/goreleaser/goreleaser/v2@latest
    if ( $LASTEXITCODE -ne 0 ) {
        Write-Error "Failed to install GoReleaser with Go"
        exit $LASTEXITCODE
    }
} elseif ( Get-Command "scoop" -ErrorAction SilentlyContinue ) {
    Write-Host "Installing GoReleaser with Scoop"

    scoop bucket add goreleaser https://github.com/goreleaser/scoop-bucket.git
    if ( $LASTEXITCODE -ne 0 ) {
        Write-Error "Failed to add GoReleaser bucket to Scoop"
        exit $LASTEXITCODE
    }

    scoop install goreleaser
    if ( $LASTEXITCODE -ne 0 ) {
        Write-Error "Failed to install GoReleaser with Scoop"
        exit $LASTEXITCODE
    }
} else {
    Write-Host "Installing GoReleaser with winget"

    winget install goreleaser
    if ( $LASTEXITCODE -ne 0 ) {
        Write-Error "Failed to install GoReleaser with winget"
        exit $LASTEXITCODE
    }
}

Write-Host "GoReleaser installed successfully"
