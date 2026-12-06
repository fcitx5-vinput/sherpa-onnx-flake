{
  stdenv,
  fetchurl,
  cmake,
  pkg-config,
  cargs,
  libpng,
  fftw,
  python3,
  kissfft,
  eigen,
  ...
}:
stdenv.mkDerivation {
  pname = "kaldi-native-fbank";
  version = "1.23.1";

  src = fetchurl {
    url = "https://github.com/csukuangfj/kaldi-native-fbank/archive/refs/tags/v1.23.1.tar.gz";
    sha256 = "c9722d55bf791d591baf6f79c8db8c66b7eeacf3bec59a4ac37864eacf2e8f37";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    python3
  ];

  buildInputs = [
    cargs
    libpng
    fftw
    kissfft
    eigen
  ];

  cmakeFlags = [
    "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"
    "-DKALDI_NATIVE_FBANK_BUILD_PYTHON=OFF"
    "-DKALDI_NATIVE_FBANK_BUILD_TESTS=OFF"
    "-DBUILD_SHARED_LIBS=OFF"
    "-DCMAKE_POSITION_INDEPENDENT_CODE=ON"
  ];

  postPatch = ''
    cat > cmake/kissfft.cmake <<'EOF'
    include_guard(GLOBAL)
    find_package(kissfft CONFIG REQUIRED)
    EOF

    cat > cmake/eigen.cmake <<'EOF'
    include_guard(GLOBAL)
    find_package(Eigen3 CONFIG REQUIRED)
    EOF

    substituteInPlace kaldi-native-fbank/csrc/rfft.cc \
      --replace '#include "kiss_fft.h"' '#include <kissfft/kiss_fft.h>' \
      --replace '#include "kiss_fftr.h"' '#include <kissfft/kiss_fftr.h>'

    substituteInPlace kaldi-native-fbank/csrc/CMakeLists.txt \
      --replace "kissfft" "kissfft-float"
  '';
}
