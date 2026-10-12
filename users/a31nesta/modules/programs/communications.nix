{ pkgs, config, lib, ... }:
{
  # Chatting apps, stuff related to communications
  home.packages = with pkgs; [
    fluffychat
    element-desktop
    telegram-desktop
    thunderbird
    webcord
  ];

  # More discord wow
  programs.vesktop = {
    enable = true;

    vencord.settings = {
          autoUpdate = true;
          autoUpdateNotification = true;
          notifyAboutUpdates = true;

          plugins = {
            ClearURLs.enabled = true;
            FixYoutubeEmbeds.enabled = true;
            CustomRPC.enabled = true;
          };
        };
  };
}
