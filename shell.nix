{ pkgs ? import <nixpkgs> { } }:

let
  drgn = pkgs.callPackage ./default.nix { };
in
pkgs.mkShell {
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

    # Code formatting and linting (as used in the project)
    python3.pkgs.black
    python3.pkgs.isort
    python3.pkgs.flake8
  ];

  shellHook = ''
    echo "drgn development environment"
    echo ""
    echo "Available commands:"
    echo "  python3 setup.py build           - Build the extension"
    echo "  python3 setup.py build_ext -i    - Build in-place"
    echo "  python3 setup.py install         - Install the package"
    echo "  python3 setup.py test            - Run tests"
    echo ""
    echo "For kernel tests in VM:"
    echo "  python3 setup.py test -K         - Run kernel tests"
    echo ""
  '';
}
