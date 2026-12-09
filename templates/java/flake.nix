{
  description = "A basic flake for Java development in Nix and NixOS";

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
            default = self'.devShells.java;

            # Java development shell
            java =
              let
                jdk = pkgs.jdk27;
              in
              pkgs.mkShell {
                meta.description = "A development shell with Java";

                env = {
                  JAVA_HOME = "${jdk}";
                };

                packages = [
                  jdk
                  # pkgs.gradle
                  # pkgs.maven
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
