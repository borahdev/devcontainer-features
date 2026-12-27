
# Infisical CLI (infisical)

Installs a pinned Infisical CLI from Infisical's signed apt repository and prepares its login directories.

## Example Usage

```json
"features": {
    "ghcr.io/borahdev/devcontainer-features/infisical:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Infisical CLI version. | string | 0.46.4 |

Infisical CLI: installs a pinned Infisical CLI from Infisical's signed apt repository and prepares the two directories that hold its login state.

## Guide

```jsonc
"features": {
  "ghcr.io/borahdev/devcontainer-features/infisical:1": {
    "version": "0.46.4"
  }
}
```

| Option | Default | Notes |
|---|---|---|
| `version` | `0.46.4` | Infisical CLI version from the apt repository. The pinned default is what this feature was checked against. |

**Login survives rebuilds.** The feature mounts one volume per dev container at `/var/lib/infisical` and links `~/.infisical` (config) and `~/infisical-keyring` (token) to it. The consuming project adds nothing.

**First login**

```bash
infisical login
infisical init        # writes .infisical.yaml with the project ID
```

**Running a command with secrets**

```bash
infisical secrets-manager run -- <command>
```

Secrets are passed to that one command only. Do not export them from `.envrc` or a shell profile, because every process in the shell would see them.

## Why

- **Pinned by default**: the feature checks the checksum of the apt signing key and refuses any other key, so the install cannot silently switch to a different repository key.
- **Login directories created at build time**: they are writable by any user (sticky, like `/tmp`), because the remote user's UID can change after the build. The CLI writes its files as `0600`.
- **Update check off**: `INFISICAL_DISABLE_UPDATE_CHECK=true` keeps the CLI from phoning home on every run.

## Quirks

- **Token store is weak protection**: without a system keyring, the login token is a file in `~/infisical-keyring`. Anyone who can read that file can use the login.
- **Same-user processes can use the CLI**: any process running as the user can call `infisical`, so it is not a boundary between tools in the container.
- **`GODEBUG=netedns0=0`**: some networks drop the EDNS0 DNS requests that Go programs send, and the CLI then hangs. The feature sets this for the whole container, so it also applies to other Go tools such as `gh` and `d2`.
- **Debian or Ubuntu only**: the apt repository is used, so Alpine is unsupported. amd64 and arm64 are supported.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/borahdev/devcontainer-features/blob/main/src/infisical/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
