{
  description = "A basic flake for C/C++ development with Nix and NixOS";

  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; };
      inherit (inputs)
        flake-parts
        ;
    in
    flake-parts.lib.mkFlake { inherit self inputs; } {
      imports = [
        # To import an internal flake module: ./other.nix
        # To import an external flake module:
        #   1. Add foo to inputs
        #   2. Add foo as a parameter to the outputs function
        #   3. Add here: foo.flakeModule
      ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem =
        {
          config,
          self',
          inputs',
          pkgs,
          system,
          ...
        }:
        {
          # Per-system attributes can be defined here. The self' and inputs'
          # module parameters provide easy access to attributes of the same
          # system.
          formatter = pkgs.nixfmt-tree;

          devShells = {
            default = self'.devShells.c;

            # C/C++ development shell
            c = pkgs.mkShell {
              meta.description = "A development shell with C/C++ tools";

              packages = with pkgs; [
                # Build tools
                cmake
                ninja

                # Debugging tools
                gdb

                # Libraries and headers
                # openssl
              ];
            };
          };
        };

      flake = {
        # The usual flake attributes can be defined here, including system-
        # agnostic ones like nixosModule and system-enumerating ones, although
        # those are more easily expressed in perSystem.
      };
    };
}
