# Packages

Requires [Lix](https://lix.systems/install/) with `nix-command` and `flakes`
enabled. Lix provides the `nix` command and uses the same `.nix` files and
Nixpkgs package collection, so the commands below still use `nix`.

Install Lix with
```sh
curl -sSf -L https://install.lix.systems/lix | sh -s -- install
```

If needed, enable these features in `~/.config/nix/nix.conf`:

```conf
experimental-features = nix-command flakes
```

- `base.nix`: packages installed on every platform.
- `linux.nix`: additional packages for Linux.
- `macos.nix`: additional packages for macOS.

Each file returns a list of Nixpkgs packages. The flake combines the base
with the current platform's list. It does not manage dotfiles or services.

Install once from this directory:

```sh
cd ~/.config/nix
nix profile install "path:$PWD#default"
```

The first run generates `flake.lock`. Keep it in version control alongside
the Nix files to reuse the pinned Nixpkgs revision on other machines.
The explicit `path:` reference includes these files even before Git tracks them.
Use an absolute path (`$PWD`) because Lix rejects a relative `path:.`
reference when updating the lock file.

After changing a package list, upgrade the existing bundle rather than
running `install` again. Find its name with `nix profile list` (normally
`nix` when installing from this directory), then use that name:

```sh
nix profile list
nix profile upgrade nix
```

To update package versions, update the lock file first, then upgrade the
bundle as above:

```sh
nix flake update
```
