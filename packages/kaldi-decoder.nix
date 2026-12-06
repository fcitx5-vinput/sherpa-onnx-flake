{
  stdenv,
  fetchurl,
  cmake,
  pkg-config,
  python3,
  kaldifst,
  eigen,
  openfst,
  ...
}:

stdenv.mkDerivation {
  pname = "kaldi-decoder";
  version = "0.4.0";

  src = fetchurl {
    url = "https://github.com/k2-fsa/kaldi-decoder/archive/refs/tags/v0.4.0.tar.gz";
    sha256 = "078f2ebb9927c19445096549f880b4ac6db14b7eeb263062f50697873901c955";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    python3
  ];

  buildInputs = [
    kaldifst
    eigen
    openfst
  ];

  cmakeFlags = [
    "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"
    "-DKALDI_DECODER_BUILD_PYTHON=OFF"
    "-DKALDI_DECODER_ENABLE_TESTS=OFF"
    "-DBUILD_SHARED_LIBS=OFF"
    "-DCMAKE_POSITION_INDEPENDENT_CODE=ON"
  ];

  postPatch = ''
    cat > cmake/eigen.cmake <<'EOF'
    include_guard(GLOBAL)
    find_package(Eigen3 CONFIG REQUIRED)
    EOF

    cat > cmake/kaldifst.cmake <<'EOF'
    include_guard(GLOBAL)
    include(FindPackageHandleStandardArgs)
    find_path(OPENFST_INCLUDE_DIR NAMES fst/fstlib.h PATH_SUFFIXES include)
    find_library(OPENFST_LIB NAMES fst PATH_SUFFIXES lib)
    find_path(KALDIFST_INCLUDE_DIR NAMES kaldifst/csrc/log.h PATH_SUFFIXES include)
    find_library(KALDIFST_LIBRARY NAMES kaldifst_core PATH_SUFFIXES lib)

    find_package_handle_standard_args(kaldifst
      REQUIRED_VARS KALDIFST_INCLUDE_DIR KALDIFST_LIBRARY OPENFST_INCLUDE_DIR OPENFST_LIB
    )

    if(kaldifst_FOUND)
      if(NOT TARGET fst)
        add_library(fst STATIC IMPORTED GLOBAL)
        set_target_properties(fst PROPERTIES
          IMPORTED_LOCATION "''${OPENFST_LIB}"
          INTERFACE_INCLUDE_DIRECTORIES "''${OPENFST_INCLUDE_DIR}"
        )
      endif()
      if(NOT TARGET kaldifst_core)
        add_library(kaldifst_core STATIC IMPORTED GLOBAL)
        set_target_properties(kaldifst_core PROPERTIES
          IMPORTED_LOCATION "''${KALDIFST_LIBRARY}"
          INTERFACE_INCLUDE_DIRECTORIES "''${KALDIFST_INCLUDE_DIR}"
          INTERFACE_LINK_LIBRARIES fst
        )
      endif()
    endif()
    EOF
  '';

  preConfigure = ''
    export KALDI_DECODER_SRC_DIR="$PWD"
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib $out/include/kaldi-decoder
    cp lib/libkaldi-decoder-core.a $out/lib/
    cp -r "$KALDI_DECODER_SRC_DIR/kaldi-decoder/csrc" $out/include/kaldi-decoder/
    runHook postInstall
  '';
}
