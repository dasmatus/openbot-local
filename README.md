# openbot-local

A public build repository for the local-only OpenBot desktop app.

It takes upstream OpenBot ([nightly-labs/openbot](https://github.com/nightly-labs/openbot)),
applies the local-only patches in [`patches/`](patches), builds the Linux
AppImage in GitHub Actions, and publishes it as a GitHub release.

## How it works

- `patches/*.patch` is the local-only change set, exported from the fork's
  `local-only-no-account` branch with `git format-patch`.
- The workflow checks out upstream OpenBot at the pinned `BASE_REF` (the
  upstream commit the patch set applies to), runs `git am` over the patches, then runs
  `bun install --frozen-lockfile` and `bun run dist:linux`.
- Every push and pull request builds the Linux AppImage, the Windows NSIS
  installer, and the macOS dmg (x64 and arm64), and uploads them as workflow
  artifacts.
- Pushing a tag that starts with `v` also creates a GitHub release with all
  installers and `SHA256SUMS` files.

## Making a release

```sh
git tag v0.85.0-local.1
git push origin v0.85.0-local.1
```

The assets are `OpenBot-local-<tag without v>-x86_64.AppImage`,
`OpenBot-local-<tag without v>-x64-setup.exe`, and
`OpenBot-local-<tag without v>-x64.dmg` / `...-arm64.dmg`.

## Notes

- The builds are unsigned: the AppImage and Windows installer warn about
  unknown publishers, and macOS Gatekeeper asks for an approval on first
  start (right-click > Open, or System Settings > Privacy & Security).

## Refreshing the patches

When the fork branch moves or upstream moves:

```sh
git clone https://github.com/dasmatus/openbot /tmp/openbot-fork
scripts/sync-patches.sh /tmp/openbot-fork
```

Then update `BASE_REF` in `.github/workflows/build.yml` to the base the
script prints, and commit the new patch files.

## Notes

- The builds are unsigned: the AppImage and Windows installer warn about
  unknown publishers, and macOS Gatekeeper asks for an approval on first
  start (right-click > Open, or System Settings > Privacy & Security).
- The build has no access to the upstream signing keys or release secrets.
- OpenBot itself is PolyForm-Noncommercial-1.0.0; these patches and builds
  are for the same noncommercial use as the fork.
