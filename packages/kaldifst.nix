{
  stdenv,
  fetchurl,
  cmake,
  pkg-config,
  python3,
  openfst,
  ...
}:

stdenv.mkDerivation {
  pname = "kaldifst";
  version = "1.9.0";

  src = fetchurl {
    url = "https://github.com/k2-fsa/kaldifst/archive/refs/tags/v1.9.0.tar.gz";
    sha256 = "225d8377d1d262e3aedab23558fead106b4cbc83462fb29f1c5e7d9e3b0c14dd";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    python3
  ];

  buildInputs = [
    openfst
  ];

  cmakeFlags = [
    "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"
    "-DKALDIFST_BUILD_PYTHON=OFF"
    "-DKALDIFST_BUILD_TESTS=OFF"
    "-DBUILD_SHARED_LIBS=OFF"
    "-DCMAKE_POSITION_INDEPENDENT_CODE=ON"
  ];

  postPatch = ''
    cat > cmake/openfst.cmake <<'EOF'
    include_guard(GLOBAL)
    include(FindPackageHandleStandardArgs)
    find_path(OPENFST_INCLUDE_DIR NAMES fst/fstlib.h PATH_SUFFIXES include)
    find_library(OPENFST_LIB NAMES fst PATH_SUFFIXES lib)
    find_library(OPENFST_FAR_LIB NAMES fstfar PATH_SUFFIXES lib)

    find_package_handle_standard_args(
      OpenFST
      REQUIRED_VARS OPENFST_INCLUDE_DIR OPENFST_LIB
    )

    if(OpenFST_FOUND)
      if(NOT TARGET fst)
        add_library(fst STATIC IMPORTED GLOBAL)
        set_target_properties(fst PROPERTIES
          IMPORTED_LOCATION "''${OPENFST_LIB}"
          INTERFACE_INCLUDE_DIRECTORIES "''${OPENFST_INCLUDE_DIR}"
        )
      endif()
      if(OPENFST_FAR_LIB AND NOT TARGET fstfar)
        add_library(fstfar STATIC IMPORTED GLOBAL)
        set_target_properties(fstfar PROPERTIES
          IMPORTED_LOCATION "''${OPENFST_FAR_LIB}"
          INTERFACE_INCLUDE_DIRECTORIES "''${OPENFST_INCLUDE_DIR}"
          INTERFACE_LINK_LIBRARIES fst
        )
      endif()
    endif()
    EOF
  '';

  preConfigure = ''
    export KALDIFST_SRC_DIR="$PWD"
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib $out/include/kaldifst
    cp lib/libkaldifst_core.a $out/lib/
    cp -r "$KALDIFST_SRC_DIR/kaldifst/csrc" $out/include/kaldifst/
    runHook postInstall
  '';
}
