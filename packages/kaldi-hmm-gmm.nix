{
  stdenv,
  fetchurl,
  cmake,
  pkg-config,
  eigen,
  kaldi-native-io,
  kaldifst,
  kaldi-decoder,
  openfst,
  ...
}:

stdenv.mkDerivation {
  pname = "kaldi-hmm-gmm";
  version = "1.2.1";

  src = fetchurl {
    url = "https://github.com/csukuangfj/kaldi-hmm-gmm/archive/refs/tags/v1.2.1.tar.gz";
    sha256 = "8344681ef464373bab54d548877ffa1cc82c16097e4f0975ce7b497c2e5b6e33";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    eigen
    kaldi-native-io
    kaldifst
    kaldi-decoder
    openfst
  ];

  cmakeFlags = [
    "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"
    "-DCMAKE_BUILD_TYPE=Release"
    "-DKHG_ENABLE_TESTS=OFF"
    "-DKHG_BUILD_PYTHON=OFF"
    "-DKHG_INSTALL_CORE_LIB=ON"
    "-DBUILD_SHARED_LIBS=OFF"
    "-DCMAKE_POSITION_INDEPENDENT_CODE=ON"
  ];

  postPatch = ''
    cat > cmake/eigen.cmake <<'EOF'
    include_guard(GLOBAL)
    find_package(Eigen3 CONFIG REQUIRED)
    EOF

    cat > cmake/kaldi-native-io.cmake <<'EOF'
    include_guard(GLOBAL)
    include(FindPackageHandleStandardArgs)
    find_path(KNIO_INCLUDE_DIR NAMES kaldi_native_io/csrc/io-funcs.h PATH_SUFFIXES include)
    find_library(KNIO_LIBRARY NAMES kaldi_native_io_core PATH_SUFFIXES lib)
    find_package_handle_standard_args(kaldi_native_io REQUIRED_VARS KNIO_INCLUDE_DIR KNIO_LIBRARY)
    if(kaldi_native_io_FOUND AND NOT TARGET kaldi_native_io_core)
      add_library(kaldi_native_io_core STATIC IMPORTED GLOBAL)
      set_target_properties(kaldi_native_io_core PROPERTIES
        IMPORTED_LOCATION "''${KNIO_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES "''${KNIO_INCLUDE_DIR}"
      )
    endif()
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

    cat > cmake/kaldi-decoder.cmake <<'EOF'
    include_guard(GLOBAL)
    include(FindPackageHandleStandardArgs)
    find_path(KALDI_DECODER_INCLUDE_DIR NAMES kaldi-decoder/csrc/faster-decoder.h PATH_SUFFIXES include)
    find_library(KALDI_DECODER_LIBRARY NAMES kaldi-decoder-core PATH_SUFFIXES lib)
    find_package_handle_standard_args(kaldi_decoder REQUIRED_VARS KALDI_DECODER_INCLUDE_DIR KALDI_DECODER_LIBRARY)
    if(kaldi_decoder_FOUND AND NOT TARGET kaldi-decoder-core)
      add_library(kaldi-decoder-core STATIC IMPORTED GLOBAL)
      set_target_properties(kaldi-decoder-core PROPERTIES
        IMPORTED_LOCATION "''${KALDI_DECODER_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES "''${KALDI_DECODER_INCLUDE_DIR}"
        INTERFACE_LINK_LIBRARIES "kaldifst_core;Eigen3::Eigen"
      )
    endif()
    EOF
  '';

  preConfigure = ''
    export KHG_SRC_DIR="$PWD"
  '';

  postInstall = ''
    mkdir -p $out/include/kaldi-hmm-gmm
    cp -r "$KHG_SRC_DIR/kaldi-hmm-gmm/csrc" $out/include/kaldi-hmm-gmm/
  '';
}
