# Networking
{ ... }:

{
  networking.networkmanager.enable = true;

  # Firewall stays on; open ports here if you ever need them:
  # networking.firewall.allowedTCPPorts = [ ];
  networking.firewall.enable = true;

  # sensible DNS defaults are handled by NetworkManager
  networking.networkmanager.dns = "systemd-resolved";
  services.resolved.enable = true;
}
