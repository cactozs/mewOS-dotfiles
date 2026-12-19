# Privilege escalation: doas instead of sudo
{ ... }:

{
  security.sudo.enable = false;

  security.doas = {
    enable = true;
    extraRules = [
      {
        users = [ "cactoz" ];
        keepEnv = true; # keeps PATH/DISPLAY so GUI tools work under doas
        persist = true; # remember auth for a few minutes
      }
    ];
  };
}
