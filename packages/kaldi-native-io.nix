{
  stdenv,
  fetchurl,
  cmake,
  python3,
  ...
}:

stdenv.mkDerivation {
  pname = "kaldi-native-io";
  version = "1.23.2";

  src = fetchurl {
    url = "https://github.com/csukuangfj/kaldi_native_io/archive/refs/tags/v1.23.2.tar.gz";
    sha256 = "8c0eadd3aa2d9cafe62e82c2e3075a57bc41cac7e83f9553671413f07b070426";
  };

  nativeBuildInputs = [
    cmake
    python3
  ];

  cmakeFlags = [
    "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"
    "-DCMAKE_BUILD_TYPE=Release"
    "-DKALDI_NATIVE_IO_BUILD_PYTHON=OFF"
    "-DKALDI_NATIVE_IO_BUILD_TESTS=OFF"
    "-DBUILD_SHARED_LIBS=OFF"
    "-DCMAKE_POSITION_INDEPENDENT_CODE=ON"
  ];

  preConfigure = ''
    export KNIO_SRC_DIR="$PWD"
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib $out/include/kaldi_native_io
    cp lib/libkaldi_native_io_core.a $out/lib/
    cp -r "$KNIO_SRC_DIR/kaldi_native_io/csrc" $out/include/kaldi_native_io/
    runHook postInstall
  '';
}
