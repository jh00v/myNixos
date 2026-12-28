{
  llama-cpp,
  lib,
  nodejs_latest,
  npmHooks,
  shaderc,
}:
# Headless Vulkan server for the Ryzen 5600G and discrete Radeon.
(llama-cpp.override {
  vulkanSupport = true;
  cpuArchDynamicDispatch = false;
}).overrideAttrs
  (old: {
    nativeBuildInputs = lib.subtractLists [
      nodejs_latest
      npmHooks.npmConfigHook
    ] old.nativeBuildInputs;
    npmDeps = null;
    buildInputs = old.buildInputs ++ [ shaderc ];
    env.NIX_LDFLAGS = "-rpath ${lib.getLib shaderc}/lib";
    # The upstream CMake target otherwise downloads shaderc during the build.
    postPatch = (old.postPatch or "") + ''
      cat > ggml/src/ggml-vulkan/cmake/shaderc.cmake <<'CMAKE'
      function(ggml_vk_add_shaderc)
        add_library(ggml-vulkan::shaderc SHARED IMPORTED)
        set_target_properties(ggml-vulkan::shaderc PROPERTIES
          IMPORTED_LOCATION "${lib.getLib shaderc}/lib/libshaderc_shared.so"
          INTERFACE_INCLUDE_DIRECTORIES "${lib.getDev shaderc}/include")
      endfunction()
      CMAKE
    '';
    preConfigure = "";
    doCheck = false;
    cmakeFlags = old.cmakeFlags ++ [
      "-DLLAMA_BUILD_UI=OFF"
      "-DLLAMA_BUILD_APP=OFF"
      "-DGGML_AVX=ON"
      "-DGGML_AVX2=ON"
      "-DGGML_FMA=ON"
      "-DGGML_F16C=ON"
    ];
  })
