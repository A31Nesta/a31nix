{ pkgs, ... }: {
  environment.systemPackages = [
    pkgs.lmstudio
    pkgs.llama-cpp-rocm

    # inputs.llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.rocm
  ];
}
