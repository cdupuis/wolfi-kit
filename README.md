# Wolfi shell kit

A Wolfi Linux shell workload for Docker Sandboxes, published from this
private repository to `ghcr.io/cdupuis/wolfi-kit`.

The workload uses glibc and includes bash, git, curl, jq, OpenSSL, sudo,
CA certificates, coreutils, findutils, tar, gzip, xz, and unzip. It runs
as `agent` with uid and gid 1000, home `/home/agent`, and working directory
`/workspace`. The user has passwordless sudo for package installation.

## Run the workload

Authenticate your host to GHCR with access to this private package, then
run the published kit from a directory you want to use as its workspace.

```sh
sbx run ghcr.io/cdupuis/wolfi-kit:latest .
```

Install packages inside the sandbox with Wolfi's package manager.

```sh
sudo apk add --no-cache ripgrep
```

Append exports to `/etc/sandbox-persistent.sh` to preserve them across
later bash invocations. Noninteractive, login, and interactive bash
shells source that file. Keep completion scripts in `.bashrc` because
their completion variables do not exist in noninteractive shells.

The workload grants runtime egress to `packages.wolfi.dev` for package
installation. Agent and tool mixins contribute their own network and
credential requests. This workload does not request host credentials.

## Build and verify

Create a BuildKit container builder if you do not already have one.

```sh
docker buildx create --name kit-builder --driver docker-container --use
```

Build and load your native platform, then exercise the workload's user,
shells, commands, sudo, Git, and persistent environment.

```sh
docker buildx build --builder kit-builder -f wolfi.yaml \
  -t wolfi-kit:dev --load .
./scripts/verify-image.sh wolfi-kit:dev
```

Export an OCI layout for the Kit conformance suite.

```sh
docker buildx build --builder kit-builder -f wolfi.yaml \
  -t wolfi-kit:dev --output type=oci,dest=/tmp/wolfi-layout,tar=false .
kit-tck validate --layout /tmp/wolfi-layout dev
```

Use `kit-tck` v3.0.0-m.14 or newer. The descriptor pins the matching
frontend release and its digest. The content recipe pins a Wolfi base
index supporting Linux amd64 and arm64. Additional packages follow the
rolling Wolfi repository, so rebuilding later can change package
versions. Consume a published image by digest when you need the exact
same artifact.

## Publication

The GitHub Actions workflow builds Linux amd64 and arm64 on native
runners through `docker/github-builder`. It publishes SBOM and provenance
attestations, validates the registry artifact with `kit-tck`, and runs
the shell checks on both platforms. Private repositories use the
builder's private signing configuration, which excludes Rekor.

Each build publishes a commit SHA tag. Only default-branch
builds update `latest`. Keep the GHCR package private when configuring
package access.

## Dependency declarations

The frontend derives `apk/<package>@<version>` entries from the image's
installed-package database. `providesFrom` adds the binary names `bash`,
`git`, `curl`, `jq`, `sudo`, `apk`, and `openssl` using the version of the
package that owns each command. The published descriptor contains those
versioned entries. It contains no build-only `providesFrom` field.

The workload has no `requires` entries. It supplies its own filesystem
and has no Debian package dependency. The descriptor offers optional
agent context versions 1 and 2 for runtime compatibility. A composition
selects one version.
