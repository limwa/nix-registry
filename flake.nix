{
  description = "A flake for simplifying repetitive tasks in Nix";

  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; };
      inherit (inputs)
        flake-parts
        ;
    in
    flake-parts.lib.mkFlake { inherit self inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem =
        {
          pkgs,
          ...
        }:
        {
          formatter = pkgs.nixfmt-tree;

          devShells.default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              tack
            ];
          };
        };

      flake = {
        meta = {
          revision = self.shortRev or self.dirtyShortRev;
        };

        overlays = {
          android = import ./overlays/android;
        };

        templates =
          let
            mkTemplate = path: {
              inherit path;
              inherit (import (path + "/flake.nix")) description;

              welcomeText = builtins.readFile (path + "/README.md");
            };
          in
          {
            addon-tack-ci = {
              path = ./templates/addon-tack-ci;
              description = "An addon you can instantiate to get auto-updating tack pins using Github Actions";
              welcomeText = ''
                # Getting started

                Open `./.github/workflows/update-lockfile.yaml` and address all of the `FIXME` comments.
              '';
            };

            basic = mkTemplate ./templates/basic;
            c = mkTemplate ./templates/c;
            ctf = mkTemplate ./templates/ctf;
            deno = mkTemplate ./templates/deno;
            elixir = mkTemplate ./templates/elixir;
            flutter = mkTemplate ./templates/flutter;
            go = mkTemplate ./templates/go;
            java = mkTemplate ./templates/java;
            latex = mkTemplate ./templates/latex;
            nodejs = mkTemplate ./templates/nodejs;
            python = mkTemplate ./templates/python;
            rust = mkTemplate ./templates/rust;
            typst = mkTemplate ./templates/typst;
          };
      };
    };
}
