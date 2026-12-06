{
  stdenv,
  fetchurl,
  cmake,
  pkg-config,
  icu,
  zlib,
  ...
}:

stdenv.mkDerivation {
  pname = "openfst";
  version = "1.8.5-2026-07-09";

  src = fetchurl {
    url = "https://github.com/csukuangfj/openfst/archive/refs/tags/v1.8.5-2026-07-09.tar.gz";
    sha256 = "2ff712a32952fcb01d351121a6bc8ccf4fdc6b2aa06ce8df2b3095dedd518c0e";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    icu
    zlib
  ];

  cmakeFlags = [
    "-DHAVE_BIN=OFF"
    "-DHAVE_SCRIPT=OFF"
    "-DHAVE_FAR=ON"
    "-DHAVE_SPECIAL=OFF"
    "-DHAVE_PYTHON=OFF"
    "-DBUILD_USE_SOLUTION_FOLDERS=OFF"
    "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"
    "-DBUILD_SHARED_LIBS=OFF"
    "-DCMAKE_POSITION_INDEPENDENT_CODE=ON"
  ];
}
