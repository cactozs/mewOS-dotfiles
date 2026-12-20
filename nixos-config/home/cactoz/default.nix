# Home Manager configuration for cactoz
{ pkgs, ... }:

{
  home = {
    username = "cactoz";
    homeDirectory = "/home/cactoz";
    stateVersion = "26.05"; # keep in sync with system.stateVersion

    sessionVariables = {
      EDITOR = "nvim";
      BROWSER = "helium";
      TERMINAL = "foot";
    };

    # Runs before any shell init: keeps the extra bins (bun, npm -g, local) on
    # PATH for every shell instead of exporting them per rc file.
    sessionPath = [
      "$HOME/.npm-global/bin"
      "$HOME/.local/bin"
      "$HOME/.bun/bin"
    ];

    packages = with pkgs; [
      nil # nix LSP
      nixfmt
      shellcheck
      ffmpeg
      fish # login shell (also set in modules/users.nix)
      dysk # the df alias below

      # ---------------------------------------------------- mew.aqua shell
      # The Quickshell shell itself (provides quickshell/qs) ...
      quickshell
      # ... and everything it shells out to: palette from the wallpaper,
      # wallpaper daemon, terminal, clipboard history, media/brightness keys,
      # night light, pixelated app icons (magick), device lists (pactl).
      matugen
      awww
      foot
      cliphist
      wl-clipboard
      playerctl
      brightnessctl
      jq
      imagemagick
      # OCR for circle-to-search in the shell, Russian + English.
      (tesseract.override { enableLanguages = [ "eng" "rus" ]; })
      pulseaudio # only for pactl, used by the sound page
      wlsunset
      polkit_gnome
    ];
  };

  # Cursor theme. Was kdePackages.breeze, whose closure is ~1.8 GiB (it drags in
  # the whole KDE frameworks + Qt speech stack) only to use its cursors.
  # Bibata is a 30 MiB icon package; keep this name in sync with
  # xcursor-theme in ~/.config/niri/small.kdl.
  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursors;
    size = 21;
    gtk.enable = true;
  };

  programs.home-manager.enable = true;

  # Minimal, non-invasive program config. Anything you already have in
  # ~/.config will be backed up as *.hm-backup the first time HM takes over.
  programs.git = {
    enable = true;
    settings = {
      user.name = "cactozs";
      user.email = "availableadress@tuta.io";
      init.defaultBranch = "main";
      pull.rebase = true;
      credential.helper = "store";
    };
  };

  programs.bat.enable = true;
  programs.fzf.enable = true;
  # ---------------------------------------------------------------- fish
  # The login shell is set in modules/users.nix; this owns its config.
  # home-manager writes ~/.config/fish/config.fish, so do not hand-edit that
  # file -- it is regenerated on every switch (old one kept as *.hm-backup).
  programs.fish = {
    enable = true;

    # Ported from the arch-dots .bashrc.
    shellAliases = {
      df = "dysk";
      ls = "eza --icons always";
      ll = "eza -la --icons always";
      tree = "eza --tree --icons";
      nv = "nvim";
      pi = "free-pi-cli";
      buff = "freebuff";
    };

    interactiveShellInit = ''
      # Monochrome, same as the old .bashrc.
      set -gx FZF_DEFAULT_OPTS '--color=bg:#000000,fg:#ffffff,hl:#ffffff,hl+:#000000,bg+:#ffffff,fg+:#000000,gutter:#000000,pointer:#ffffff,marker:#ffffff,prompt:#ffffff,spinner:#ffffff,info:#ffffff,border:#ffffff,header:#ffffff'
      set -gx EZA_COLORS 'fi=38;2;255;255;255:di=1;38;2;255;255;255:ex=4;38;2;255;255;255:ln=3;38;2;255;255;255:or=7:pi=7:so=7:bd=7:cd=7:xx=38;2;255;255;255:da=38;2;255;255;255:in=38;2;255;255;255:bl=38;2;255;255;255:hd=1;38;2;255;255;255:lc=38;2;255;255;255:lm=38;2;255;255;255:df=38;2;255;255;255:ds=38;2;255;255;255:lp=38;2;255;255;255:oc=38;2;255;255;255:uu=1;38;2;255;255;255:uR=7:un=38;2;255;255;255:gu=1;38;2;255;255;255:gR=7:gn=38;2;255;255;255:sn=38;2;255;255;255:sb=38;2;255;255;255:ga=38;2;255;255;255:gm=1;38;2;255;255;255:gd=38;2;255;255;255:gv=38;2;255;255;255:gt=38;2;255;255;255:gi=38;2;255;255;255:gc=7:Gm=1;38;2;255;255;255:Go=38;2;255;255;255:Gc=38;2;255;255;255:Gd=1;38;2;255;255;255:ur=38;2;255;255;255:uw=38;2;255;255;255:ux=4;38;2;255;255;255:ue=4;38;2;255;255;255:gr=38;2;255;255;255:gw=38;2;255;255;255:gx=4;38;2;255;255;255:tr=38;2;255;255;255:tw=38;2;255;255;255:tx=4;38;2;255;255;255:su=1;38;2;255;255;255:sf=1;38;2;255;255;255:xa=38;2;255;255;255'
    '';

    # Code below was run and checked with fish 4.9 before being written here.
    functions = {
      # Same prompt as the bash one: user@host:path, git state, dim time,
      # then a blank line above it (the old PROMPT_COMMAND='printf "\n"').
      fish_prompt = ''
        set -l code $status

            echo

            set_color -o white
            echo -n (whoami)
            set_color normal
            set_color white
            echo -n "@"
            set_color normal
            set_color -o white
            echo -n (prompt_hostname)
            set_color normal

            set_color white
            echo -n ":"
            set_color -o white
            echo -n (prompt_pwd)
            set_color normal

            # git branch: * dirty, check clean (same as the bash prompt)
            if git rev-parse --is-inside-work-tree &>/dev/null
                set -l branch (git branch --show-current)
                set -l dirty (git status --porcelain 2>/dev/null)
                set_color white
                if test (count $dirty) -gt 0
                    echo -n " * "
                else
                    echo -n " ✓ "
                end
                echo -n $branch
                set_color normal
            end

            # time, dim
            printf " \e[2m%s\e[0m " (date +%H:%M)
            if test $code -eq 0
                set_color white
                echo -n "❯ "
            else
                set_color red
                echo -n "❯ "
            end
        set_color normal
      '';

      # No "welcome to fish" banner.
      fish_greeting = "";
    };
  };
}
