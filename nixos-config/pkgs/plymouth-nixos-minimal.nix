# Minimal Plymouth theme: pure black background, white NixOS snowflake logo
# slightly above center, thin white progress bar underneath.
#
# Layout is computed at runtime from the screen size (script module), so it
# looks the same on 1080p and 1440p panels.
{ stdenv, nixos-icons, imagemagick }:

stdenv.mkDerivation {
  pname = "plymouth-theme-nixos-minimal";
  version = "1.0";

  dontUnpack = true;
  nativeBuildInputs = [ imagemagick ];

  installPhase = ''
    runHook preInstall

    themeDir=$out/share/plymouth/themes/nixos-minimal
    mkdir -p "$themeDir"

    # 512x512 white snowflake from nixos-icons.
    cp ${nixos-icons}/share/icons/hicolor/512x512/apps/nix-snowflake-white.png \
      "$themeDir/logo.png"

    # Progress bar pieces (400x4, rounded ends): dim track + white fill.
    # PNG32: keeps the rounded corners transparent (otherwise ImageMagick
    # drops the alpha channel and paints them black).
    magick -size 400x4 xc:none -fill '#1e1e1e' \
      -draw 'roundrectangle 0,0 399,3 2,2' PNG32:"$themeDir/progress_box.png"
    magick -size 400x4 xc:none -fill '#ffffff' \
      -draw 'roundrectangle 0,0 399,3 2,2' PNG32:"$themeDir/progress_bar.png"

    # Password bullet (white dot).
    magick -size 12x12 xc:none -fill '#ffffff' \
      -draw 'circle 6,6 6,1' PNG32:"$themeDir/bullet.png"

    cat > "$themeDir/nixos-minimal.plymouth" <<EOF
    [Plymouth Theme]
    Name=nixos-minimal
    Description=NixOS snowflake on black with a thin progress bar
    ModuleName=script

    [script]
    ImageDir=$themeDir
    ScriptFile=$themeDir/nixos-minimal.script
    EOF

    cat > "$themeDir/nixos-minimal.script" <<'EOF'
    # Minimal NixOS splash: black background, white logo, thin progress bar.

    Window.SetBackgroundTopColor(0.0, 0.0, 0.0);
    Window.SetBackgroundBottomColor(0.0, 0.0, 0.0);

    screen.w = Window.GetWidth(0);
    screen.h = Window.GetHeight(0);
    screen.half.w = screen.w / 2;
    screen.half.h = screen.h / 2;

    status = "normal";

    # --- logo ---
    logo.size = Math.Int(screen.h * 0.28);
    logo.image = Image("logo.png").Scale(logo.size, logo.size);
    logo.sprite = Sprite(logo.image);
    logo.sprite.SetX(Window.GetX() + screen.half.w - logo.size / 2);
    logo.sprite.SetY(Window.GetY() + Math.Int(screen.h * 0.34));
    logo.sprite.SetOpacity(1.0);

    # --- progress bar ---
    bar.w = Math.Int(screen.w * 0.18);
    bar.h = Math.Int(screen.h / 240);
    if (bar.h < 3)
      {
        bar.h = 3;
      }

    bar.center.w = bar.w / 2;
    bar.x = Window.GetX() + screen.half.w - bar.center.w;
    bar.y = Window.GetY() + Math.Int(screen.h * 0.34) + logo.size + Math.Int(screen.h * 0.07);

    box.image = Image("progress_box.png").Scale(bar.w, bar.h);
    box.sprite = Sprite(box.image);
    box.sprite.SetPosition(bar.x, bar.y, 20);

    bar.original = Image("progress_bar.png");
    bar.current.w = 0;
    bar.image = bar.original.Scale(1, bar.h);
    bar.sprite = Sprite(bar.image);
    bar.sprite.SetPosition(bar.x, bar.y, 21);
    bar.sprite.SetOpacity(0.0);

    fun progress_callback (duration, progress)
      {
        new_w = Math.Int(bar.w * progress);
        if (new_w < 1)
          {
            new_w = 1;
          }
        if (new_w > bar.w)
          {
            new_w = bar.w;
          }
        if (new_w != bar.current.w)
          {
            bar.current.w = new_w;
            bar.image = bar.original.Scale(new_w, bar.h);
            bar.sprite.SetImage(bar.image);
            bar.sprite.SetOpacity(1.0);
          }
      }

    Plymouth.SetBootProgressFunction(progress_callback);

    # --- password prompt ---
    bullet.image = Image("bullet.png");
    bullets = null;
    prompt = null;

    fun display_normal_callback ()
      {
        global.status = "normal";
        if (prompt)
          {
            prompt.sprite.SetOpacity(0);
          }
        for (i = 0; bullets[i]; i++)
          {
            bullets[i].sprite.SetOpacity(0);
          }
      }

    fun display_password_callback (prompt_text, bullet_count)
      {
        global.status = "password";
        prompt.image = Image.Text(prompt_text, 1, 1, 1);
        if (!prompt.sprite)
          {
            prompt.sprite = Sprite(prompt.image);
          }
        else
          {
            prompt.sprite.SetImage(prompt.image);
          }
        prompt.sprite.SetPosition(Window.GetX() + screen.half.w - prompt.image.GetWidth() / 2,
                                  Window.GetY() + Math.Int(screen.h * 0.34) + logo.size + Math.Int(screen.h * 0.17),
                                  30);

        total.w = bullet_count * bullet.image.GetWidth();
        start.x = Window.GetX() + screen.half.w - total.w / 2;
        start.y = Window.GetY() + Math.Int(screen.h * 0.34) + logo.size + Math.Int(screen.h * 0.17) + prompt.image.GetHeight() + 10;

        for (i = 0; bullets[i] || i < bullet_count; i++)
          {
            if (!bullets[i])
              {
                bullets[i].sprite = Sprite(bullet.image);
                bullets[i].sprite.SetPosition(start.x + i * bullet.image.GetWidth(), start.y, 31);
              }
            if (i < bullet_count)
              {
                bullets[i].sprite.SetOpacity(1);
              }
            else
              {
                bullets[i].sprite.SetOpacity(0);
              }
          }
      }

    Plymouth.SetDisplayNormalFunction(display_normal_callback);
    Plymouth.SetDisplayPasswordFunction(display_password_callback);

    # --- messages (shutdown/fsck errors etc.) ---
    message.sprite = Sprite();
    message.sprite.SetPosition(10, 10, 10000);
    message.sprite.SetOpacity(0);

    fun display_message_callback (text)
      {
        message.image = Image.Text(text, 1, 1, 1);
        message.sprite.SetImage(message.image);
        message.sprite.SetPosition(Window.GetX() + screen.half.w - message.image.GetWidth() / 2,
                                   Window.GetY() + screen.h - message.image.GetHeight() * 2,
                                   10000);
        message.sprite.SetOpacity(1);
      }

    fun hide_message_callback (text)
      {
        message.sprite.SetOpacity(0);
      }

    Plymouth.SetDisplayMessageFunction(display_message_callback);
    Plymouth.SetHideMessageFunction(hide_message_callback);

    # --- password request (question prompt) ---
    answer = null;

    fun display_question_callback (prompt_text, entry_text)
      {
        question.image = Image.Text(prompt_text + " " + entry_text, 1, 1, 1);
        if (!question.sprite)
          {
            question.sprite = Sprite(question.image);
          }
        else
          {
            question.sprite.SetImage(question.image);
          }
        question.sprite.SetPosition(Window.GetX() + screen.half.w - question.image.GetWidth() / 2,
                                    Window.GetY() + Math.Int(screen.h * 0.85),
                                    10000);
        answer = null;
      }

    Plymouth.SetDisplayQuestionFunction(display_question_callback);

    fun quit_callback ()
      {
        logo.sprite.SetOpacity(1.0);
      }

    Plymouth.SetQuitFunction(quit_callback);
    EOF

    runHook postInstall
  '';

  meta = {
    description = "Minimal Plymouth theme with the NixOS snowflake on black";
    platforms = [ "x86_64-linux" ];
  };
}
