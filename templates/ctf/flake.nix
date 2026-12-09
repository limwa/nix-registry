{
  description = "A flake for Capture The Flag competitions";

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

          packages = {
            cyberchef = pkgs.writeShellApplication {
              name = "cyberchef";

              runtimeInputs = [
                pkgs.xdg-utils
              ];

              text = ''
                xdg-open "https://cyberchef.io/" > /dev/null
              '';
            };

            revshells = pkgs.writeShellApplication {
              name = "revshells";

              runtimeInputs = [
                pkgs.xdg-utils
              ];

              text = ''
                xdg-open "https://www.revshells.com/" > /dev/null
              '';
            };
          };

          devShells = {
            default = self'.devShells.ctf;

            # CTF shell
            ctf = pkgs.mkShell {
              meta.description = "A shell with common CTF tools";

              packages = with pkgs; [
                self'.packages.cyberchef
                self'.packages.revshells

                (python3.withPackages (ps: [
                  ps.requests
                  ps.beautifulsoup4
                  ps.pwntools
                  ps.cryptography
                  ps.pillow
                  ps.jwt
                ]))

                gef
                ghidra
                hashcat
                john
                netcat
                nmap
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
