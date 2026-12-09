{
  description = "A basic flake for Flutter development with Nix and NixOS";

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
        let
          # Reuse the same Android SDK, JDK and Flutter versions across all derivations
          androidComposition = pkgs.androidenv.composeAndroidPackages {
            includeNDK = "if-supported";

            buildToolsVersions = [ "35.0.0" ];
            cmakeVersions = [ "3.22.1" ];
            platformVersions = [ "36" ];
            ndkVersions = [ "27.0.12077973" ];
          };

          flutter = pkgs.flutter335;
          jdk = pkgs.jdk17;
        in
        {
          # Per-system attributes can be defined here. The self' and inputs'
          # module parameters provide easy access to attributes of the same
          # system.
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;

            config = {
              allowUnfree = true;
              android_sdk.accept_license = true;
            };

            overlays = [
              # For hardware-accelerated Android emulator on NixOS
              inputs.limwa.overlays.android
            ];
          };

          formatter = pkgs.nixfmt-tree;

          packages = {
            emulator =
              let
                # By default, the emulator uses the platform version of the last platform
                # specified in the Android SDK
                #
                # If you want to use a different platform version, you can change the
                # `platformVersion` variable below.
                platformVersion = pkgs.lib.getVersion (pkgs.lib.last androidComposition.platforms);
              in
              pkgs.limwa.android.wrapEmulatorWith
                {
                  meta.description = "An Android emulator, running SDK version ${platformVersion}";
                  useHardwareGraphics = "vulkan";
                }
                (
                  pkgs.androidenv.emulateApp {
                    name = "my-emulator";
                    deviceName = "my_emulator";

                    inherit platformVersion;
                    systemImageType = "google_apis_playstore";

                    # The emulator uses the instruction set of the host system
                    # to avoid emulating alien architectures (e.g. arm64 on x86_64)
                    #
                    # If you want to emulate a specific architecture, you can change
                    # the ABI version below.
                    abiVersion =
                      if pkgs.stdenv.isAarch32 then
                        "armeabi-v7a"
                      else if pkgs.stdenv.isAarch64 then
                        "arm64-v8a"
                      else if pkgs.stdenv.isx86_32 then
                        "x86"
                      else if pkgs.stdenv.isx86_64 then
                        "x86_64"
                      else
                        throw "Please specify an ABI version for your system";

                    # Specify user home to speed up boot times and avoid creating
                    # a lot of avd instances taking up disk space
                    androidUserHome = "\$HOME/.android";
                  }
                );
          };

          devShells = {
            default = self'.devShells.flutter;

            # Flutter development shell
            flutter = pkgs.mkShell rec {
              meta.description = "A development shell with Flutter and an Android SDK installation";

              env = {
                # Android environment variables
                ANDROID_HOME = "${androidComposition.androidsdk}/libexec/android-sdk";
                GRADLE_OPTS =
                  let
                    buildToolsVersion = pkgs.lib.getVersion (builtins.elemAt androidComposition.build-tools 0);
                  in
                  "-Dorg.gradle.project.android.aapt2FromMavenOverride=${env.ANDROID_HOME}/build-tools/${buildToolsVersion}/aapt2";

                # Java environment variables
                JAVA_HOME = "${jdk}";
              };

              packages = [
                androidComposition.androidsdk
                flutter
                jdk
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
