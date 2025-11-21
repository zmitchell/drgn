{ lib
, stdenv
, fetchFromGitHub
, python3
, autoconf
, automake
, libtool
, pkg-config
, elfutils
, zlib
, xz
, check
, libkdumpfile ? null
, withLibkdumpfile ? true
, withDebuginfod ? true
}:

python3.pkgs.buildPythonApplication rec {
  pname = "drgn";
  version = "0.0.33";

  src = ./.;

  # Use setuptools-based build
  pyproject = true;
  build-system = with python3.pkgs; [
    setuptools
  ];

  # Build-time dependencies
  nativeBuildInputs = [
    pkg-config
    # autotools needed by setup.py to build libdrgn
    autoconf
    automake
    libtool
  ];

  # Runtime and compile-time dependencies
  buildInputs = [
    elfutils
    zlib
    xz
    check
  ] ++ lib.optionals (withLibkdumpfile && libkdumpfile != null) [
    libkdumpfile
  ];

  # Configure flags for the libdrgn autotools build
  # These are passed to setup.py which forwards them to configure
  preBuild = ''
    export CONFIGURE_FLAGS="
      ${lib.optionalString (!withDebuginfod) "--without-debuginfod"}
      ${lib.optionalString (!withLibkdumpfile || libkdumpfile == null) "--without-libkdumpfile"}
    "
  '';

  # Tests require kernel access and are quite complex to set up
  doCheck = false;

  # The Python package includes both the Python modules and the compiled C extension
  pythonImportsCheck = [ "drgn" ];

  meta = with lib; {
    description = "Programmable debugger with an emphasis on programmability";
    longDescription = ''
      drgn (pronounced "dragon") is a debugger with an emphasis on programmability.
      drgn exposes the types and variables in a program for easy, expressive
      scripting in Python. It is designed as a library that can be used to build
      debugging and introspection tools. It was developed at Meta for debugging the
      Linux kernel, but it can also debug userspace programs written in C.
    '';
    homepage = "https://github.com/osandov/drgn";
    license = licenses.lgpl21Plus;
    maintainers = [ ];
    platforms = platforms.linux;
    mainProgram = "drgn";
  };
}
