{
  description = "Sherpa-onnx flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        # "i686-linux" # broken
        # "x86_64-darwin"
        # "aarch64-darwin"
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;
      pkgsFor = system: import nixpkgs { inherit system; };
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
          inherit (pkgs) callPackage;

          localPackages = rec {
            cargs = callPackage ./packages/cargs.nix { };
            kissfft = callPackage ./packages/kissfft.nix { };
            kaldi-native-fbank = callPackage ./packages/kaldi-native-fbank.nix {
              inherit cargs kissfft;
            };
            kaldi-native-io = callPackage ./packages/kaldi-native-io.nix { };
            nlohmann_json = callPackage ./packages/nlohmann-json.nix { };
            simple-sentencepiece = callPackage ./packages/simple-sentencepiece.nix { };
            utf8proc = callPackage ./packages/utf8proc.nix { };
            openfst = callPackage ./packages/openfst.nix { };
            kaldifst = callPackage ./packages/kaldifst.nix { inherit openfst; };
            kaldi-decoder = callPackage ./packages/kaldi-decoder.nix {
              inherit openfst kaldifst;
            };
            kaldi-hmm-gmm = callPackage ./packages/kaldi-hmm-gmm.nix {
              inherit openfst kaldifst kaldi-decoder kaldi-native-io;
            };

            sherpa-onnx = callPackage ./packages/sherpa-onnx.nix {
              inherit
                openfst
                kaldifst
                kaldi-decoder
                kaldi-native-fbank
                kaldi-native-io
                kaldi-hmm-gmm
                nlohmann_json
                simple-sentencepiece
                utf8proc
                kissfft
                ;
              sharedLibs = true;
            };

            default = sherpa-onnx;
          };
        in
        localPackages
      );
    };
}
