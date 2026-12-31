{
  perSystem = { pkgs, self', ... }: {
    packages.dory =
      let
        model = import ./_dory-model.nix;
        config.providers.local-dory = {
          baseUrl = "http://127.0.0.1:11436/v1";
          api = "openai-completions";
          apiKey = "$DORY_API_KEY";
          models = [ model ];
        };
      in
      pkgs.writeShellApplication {
        name = "dory";
        runtimeInputs = [
          self'.packages.dory-server
        ]
        ++ (with pkgs; [
          pi-coding-agent
          systemd
          coreutils
          curl
          ripgrep
          fd
        ]);
        runtimeEnv = {
          DORY_CONTEXT = toString model.contextWindow;
          DORY_MODELS = pkgs.writeText "dory-models.json" (builtins.toJSON config);
          DORY_PYTHON = "${pkgs.python3}/bin/python3";
          DORY_BENCH_SCRIPT = "${../../scripts/dory-bench.py}";
        };
        text = builtins.readFile ../../scripts/dory;
      };
    packages.dory-server = pkgs.stdenv.mkDerivation {
      pname = "dory-server";
      patches = [ ./dory-vulkan.patch ];
      version = "2.0-c7a2009";
      src = pkgs.fetchzip {
        url = "https://codeload.github.com/shan18/llama.cpp/tar.gz/c7a2009584dce855eb7dece379010e89f1ceb521";
        extension = "tar.gz";
        hash = "sha256-LyUc6vQU5Dfri876p0dEoqHihVcPd1oyyFfyZ7+7/xE=";
      };
      nativeBuildInputs = with pkgs; [
        cmake
        ninja
        shaderc
      ];
      buildInputs = with pkgs; [
        vulkan-headers
        vulkan-loader
      ];
      cmakeFlags = [
        "-DGGML_VULKAN=ON"
        "-DGGML_NATIVE=OFF"
        "-DGGML_AVX=ON"
        "-DGGML_AVX2=ON"
        "-DGGML_F16C=ON"
        "-DGGML_FMA=ON"
        "-DLLAMA_BUILD_UI=OFF"
        "-DLLAMA_BUILD_TESTS=OFF"
        "-DBUILD_SHARED_LIBS=OFF"
      ];
      ninjaFlags = [
        "llama-server"
        "llama-quantize"
      ];
      installPhase = ''
        install -Dt "$out/bin" bin/llama-server bin/llama-quantize
      '';
    };
  };
}
