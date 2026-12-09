# Getting started

Thank you for using this template! To get started, run the following commands:

1. `nix-build .tack -A _patched -o .tack/patched` to materialize patched dependencies.
2. `direnv allow`, if you're using nix-direnv; or `nix develop`, otherwise.
3. `tack update`, to update the pins to the latest version.
