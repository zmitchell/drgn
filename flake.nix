{
  description = "drgn - Programmable debugger";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        drgn = pkgs.callPackage ./default.nix {
          python3 = pkgs.python3;
          withLibkdumpfile = true;
          withDebuginfod = true;
        };

      in
      {
        packages = {
          default = drgn;
          drgn = drgn;

          # Variant without optional dependencies
          drgn-minimal = pkgs.callPackage ./default.nix {
            python3 = pkgs.python3;
            withLibkdumpfile = false;
            withDebuginfod = false;
          };
        };

        # Development shell with all dependencies
        devShells.default = pkgs.mkShell {
          inputsFrom = [ drgn ];

          packages = with pkgs; [
            # Build tools
            autoreconfHook
            automake
            autoconf
            libtool
            pkg-config

            # Python development
            python3
            python3.pkgs.pip
            python3.pkgs.setuptools

            # Dependencies
            elfutils
            zlib
            xz
            check
            libkdumpfile

            # Development tools
            git
            gdb
          ];

          shellHook = ''
            echo "drgn development environment"
            echo "To build: python3 setup.py build"
            echo "To install: python3 setup.py install"
            echo "To test: python3 setup.py test"
          '';
        };

        # Formatter for the flake itself
        formatter = pkgs.nixpkgs-fmt;
      }
    );
}
