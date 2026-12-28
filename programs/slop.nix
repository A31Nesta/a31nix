{ pkgs, inputs, ... }: {
   environment.systemPackages = [
    pkgs.lmstudio
    # pkgs.llama-cpp-rocm
    inputs.llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.rocm
    inputs.rusting-strata.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.radiance.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # services.open-webui = {
  #   enable = true;
  #   port = 8080;
  #   environment = {
  #     OPENAI_API_BASE_URL = "http://127.0.0.1:8090/v1";
  #     WEBUI_AUTH = "True";
  #   };
  # };
}
