# Cloudflavor Homebrew Tap

This is the official Cloudflavor Homebrew tap.

## Opal

The Homebrew formula name is `opal-cli`.
The installed executable is still:

```bash
opal
```

The formula is named `opal-cli` because `opal` already exists in `homebrew/core` for the Ruby-to-JavaScript transpiler.

If you already have Homebrew core's `opal` installed, uninstall it first because both formulae install an `opal` executable.

Install the tap and formula:

```bash
brew tap cloudflavor/tap
brew install cloudflavor/tap/opal-cli
```

Check the installed version:

```bash
opal --version
```

## Parley

The Homebrew formula name is `parley-cli`.
The installed executable is still:

```bash
parley
```

Parley does not have any extra dependencies beyond the Rust toolchain (which is handled by Homebrew during installation).

Install the tap and formula:

```bash
brew tap cloudflavor/tap
brew install cloudflavor/tap/parley-cli
```

Check the installed version:

```bash
parley --version
```

## Kalisto

Kalisto runs local k3s clusters: Apple containers by default on macOS, and
Firecracker microVMs on Linux.

```bash
brew tap cloudflavor/tap
brew install cloudflavor/tap/kalisto
```

The formula installs the CLI plus the host tools the backend needs. On macOS 26
and newer it depends on Apple's `container`; start that service in your login
session before `kalisto pull`. On Linux it installs Firecracker and the networking,
SSH, checksum and decompression tools, but you still supply a
Firecracker-compatible kernel and raw ext4 rootfs.

```bash
kalisto pull --addons cni/cilium \
  --firecracker-kernel <kernel> --firecracker-rootfs <rootfs>
```

Formula maintenance differs from the other products here: `Formula/kalisto.rb` is
generated from the published release archives by
`scripts/release/homebrew.py render` in the Kalisto repository, and the release
workflow commits the result to this tap after each stable `vMAJOR.MINOR.PATCH`
release. Do not hand-edit the version, `url` or `sha256` values; change the
generator instead.

## How to Release

1. Publish the new Opal release on GitHub.
2. Make sure the release includes all supported tarballs:
   - macOS `arm64`
   - Linux `arm64`
   - Linux `x86_64`
3. Compute the SHA-256 for each tarball:

   ```bash
   shasum -a 256 opal-<version>-<target>.tar.gz
   ```

4. Update `Formula/opal-cli.rb` with:
   - the new `version`
   - the matching `url` values
   - the matching `sha256` values
   - any formula metadata that changed
5. Validate the formula:

   ```bash
   brew style Formula/opal-cli.rb
   ruby -c Formula/opal-cli.rb
   ```

6. Commit and push the change to the default branch of `cloudflavor/homebrew-tap`.
7. Verify the updated tap:

   ```bash
   brew update
   brew livecheck cloudflavor/tap/opal-cli
   brew upgrade cloudflavor/tap/opal-cli
   ```

Kalisto follows the same sequence with one difference: its formula is generated
from the published release archives by `scripts/release/homebrew.py render` in the
Kalisto repository, and the release workflow commits it here after each stable
`vMAJOR.MINOR.PATCH` release. Regenerate rather than hand-edit it.

Notes:

- `livecheck` is already configured in `Formula/opal-cli.rb` to track both stable tags and `-rcN` tags.
- If upstream asset names change or a platform is added or removed, update the corresponding `url` and `sha256` entries in `Formula/opal-cli.rb`.