{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  autoPatchelfHook,
  onnxruntime,
  alsa-lib,
  kaldi-native-fbank,
  kaldi-native-io,
  kaldi-hmm-gmm,
  nlohmann_json,
  simple-sentencepiece,
  utf8proc,
  kaldi-decoder,
  kaldifst,
  openfst,
  eigen,
  kissfft,
  sharedLibs ? false,
  enableTTS ? false,
  ...
}:
stdenv.mkDerivation {
  pname = "sherpa-onnx";
  version = "2.0.3";

  src = fetchFromGitHub {
    owner = "k2-fsa";
    repo = "sherpa-onnx";
    rev = "38016c6e0622e90bf417c35e8b47e0eb805af417";
    sha256 = "sha256-KLiV4ea8jQbHGCPRKswseSOXTkOwlY1G5/YlhXqzs7M=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    autoPatchelfHook
  ];

  buildInputs = [
    onnxruntime
    alsa-lib
    kaldi-native-fbank
    kaldi-native-io
    kaldi-hmm-gmm
    nlohmann_json
    simple-sentencepiece
    utf8proc
    kaldi-decoder
    kaldifst
    openfst
    eigen
    kissfft
  ];

  patches = [
    ../patches/sherpa_onnx_properly_link_deps_in_core.patch
  ];

  postPatch = ''
    cat > cmake/json.cmake <<'EOF'
    include_guard(GLOBAL)
    find_package(nlohmann_json CONFIG REQUIRED)
    EOF

    cat > cmake/kissfft.cmake <<'EOF'
    include_guard(GLOBAL)
    find_package(kissfft CONFIG REQUIRED)
    EOF

    cat > cmake/openfst.cmake <<'EOF'
    include_guard(GLOBAL)
    include(FindPackageHandleStandardArgs)
    find_path(OPENFST_INCLUDE_DIR NAMES fst/fstlib.h PATH_SUFFIXES include)
    find_library(OPENFST_LIB NAMES fst PATH_SUFFIXES lib)
    find_library(OPENFST_FAR_LIB NAMES fstfar PATH_SUFFIXES lib)
    find_package_handle_standard_args(OpenFST REQUIRED_VARS OPENFST_INCLUDE_DIR OPENFST_LIB)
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

    cat > cmake/kaldifst.cmake <<'EOF'
    include_guard(GLOBAL)
    include(FindPackageHandleStandardArgs)
    find_path(KALDIFST_INCLUDE_DIR NAMES kaldifst/csrc/log.h PATH_SUFFIXES include)
    find_library(KALDIFST_LIBRARY NAMES kaldifst_core PATH_SUFFIXES lib)
    find_package_handle_standard_args(kaldifst REQUIRED_VARS KALDIFST_INCLUDE_DIR KALDIFST_LIBRARY)
    if(kaldifst_FOUND AND NOT TARGET kaldifst_core)
      add_library(kaldifst_core STATIC IMPORTED GLOBAL)
      set_target_properties(kaldifst_core PROPERTIES
        IMPORTED_LOCATION "''${KALDIFST_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES "''${KALDIFST_INCLUDE_DIR}"
        INTERFACE_LINK_LIBRARIES fst
      )
    endif()
    EOF

    cat > cmake/kaldi-native-fbank.cmake <<'EOF'
    include_guard(GLOBAL)
    include(FindPackageHandleStandardArgs)
    find_path(KALDI_NATIVE_FBANK_INCLUDE_DIR NAMES kaldi-native-fbank/csrc/feature-fbank.h PATH_SUFFIXES include)
    find_library(KALDI_NATIVE_FBANK_LIBRARY NAMES kaldi-native-fbank-core PATH_SUFFIXES lib)
    find_package_handle_standard_args(kaldi_native_fbank REQUIRED_VARS KALDI_NATIVE_FBANK_INCLUDE_DIR KALDI_NATIVE_FBANK_LIBRARY)
    if(kaldi_native_fbank_FOUND AND NOT TARGET kaldi-native-fbank-core)
      add_library(kaldi-native-fbank-core STATIC IMPORTED GLOBAL)
      set_target_properties(kaldi-native-fbank-core PROPERTIES
        IMPORTED_LOCATION "''${KALDI_NATIVE_FBANK_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES "''${KALDI_NATIVE_FBANK_INCLUDE_DIR}"
      )
    endif()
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
      )
    endif()
    EOF

    cat > cmake/kaldi-hmm-gmm.cmake <<'EOF'
    include_guard(GLOBAL)
    include(FindPackageHandleStandardArgs)
    find_path(KHG_INCLUDE_DIR NAMES kaldi-hmm-gmm/csrc/am-diag-gmm.h PATH_SUFFIXES include)
    find_library(KHG_LIBRARY NAMES kaldi-hmm-gmm-core PATH_SUFFIXES lib)
    find_package_handle_standard_args(kaldi_hmm_gmm REQUIRED_VARS KHG_INCLUDE_DIR KHG_LIBRARY)
    if(kaldi_hmm_gmm_FOUND AND NOT TARGET kaldi-hmm-gmm-core)
      add_library(kaldi-hmm-gmm-core STATIC IMPORTED GLOBAL)
      set_target_properties(kaldi-hmm-gmm-core PROPERTIES
        IMPORTED_LOCATION "''${KHG_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES "''${KHG_INCLUDE_DIR}"
      )
    endif()
    EOF

    cat > cmake/simple-sentencepiece.cmake <<'EOF'
    include_guard(GLOBAL)
    include(FindPackageHandleStandardArgs)
    find_path(SIMPLE_SENTENCEPIECE_INCLUDE_DIR NAMES ssentencepiece/csrc/ssentencepiece.h PATH_SUFFIXES include)
    find_library(SIMPLE_SENTENCEPIECE_LIBRARY NAMES ssentencepiece_core PATH_SUFFIXES lib)
    find_package_handle_standard_args(simple_sentencepiece REQUIRED_VARS SIMPLE_SENTENCEPIECE_INCLUDE_DIR SIMPLE_SENTENCEPIECE_LIBRARY)
    if(simple_sentencepiece_FOUND AND NOT TARGET ssentencepiece_core)
      add_library(ssentencepiece_core STATIC IMPORTED GLOBAL)
      set_target_properties(ssentencepiece_core PROPERTIES
        IMPORTED_LOCATION "''${SIMPLE_SENTENCEPIECE_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES "''${SIMPLE_SENTENCEPIECE_INCLUDE_DIR}"
      )
    endif()
    EOF

    cat > cmake/utf8proc.cmake <<'EOF'
    include_guard(GLOBAL)
    include(FindPackageHandleStandardArgs)
    find_path(UTF8PROC_INCLUDE_DIR NAMES utf8proc.h PATH_SUFFIXES include)
    find_library(UTF8PROC_LIBRARY NAMES utf8proc PATH_SUFFIXES lib)
    find_package_handle_standard_args(utf8proc REQUIRED_VARS UTF8PROC_INCLUDE_DIR UTF8PROC_LIBRARY)
    if(utf8proc_FOUND AND NOT TARGET utf8proc)
      add_library(utf8proc UNKNOWN IMPORTED GLOBAL)
      set_target_properties(utf8proc PROPERTIES
        IMPORTED_LOCATION "''${UTF8PROC_LIBRARY}"
        INTERFACE_INCLUDE_DIRECTORIES "''${UTF8PROC_INCLUDE_DIR}"
      )
    endif()
    EOF
  '';

  cmakeFlags = [
    "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"
    "-DCMAKE_BUILD_TYPE=Release"
    "-DSHERPA_ONNX_ENABLE_BINARY=OFF"
    "-DSHERPA_ONNX_ENABLE_TESTS=OFF"
    "-DSHERPA_ONNX_ENABLE_WEBSOCKET=OFF"
    "-DSHERPA_ONNX_ENABLE_SPEAKER_DIARIZATION=OFF"
    "-DSHERPA_ONNX_ENABLE_PORTAUDIO=ON"
    (if enableTTS then "-DSHERPA_ONNX_ENABLE_TTS=ON" else "-DSHERPA_ONNX_ENABLE_TTS=OFF")
    (if sharedLibs then "-DBUILD_SHARED_LIBS=ON" else "-DBUILD_SHARED_LIBS=OFF")
  ];
}
