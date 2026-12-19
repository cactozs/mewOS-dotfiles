# OpenDeck device plugin for the FIFINE Ampligame D6 (15 keys, 3x5, 3142:0007).
# Upstream only ships prebuilt binaries, so the Linux one gets its ELF
# interpreter/rpath patched to run on NixOS.
{
  lib,
  stdenvNoCC,
  fetchzip,
  autoPatchelfHook,
  glibc,
}:

stdenvNoCC.mkDerivation {
  pname = "opendeck-ampgd6";
  version = "0.2.2";

  src = fetchzip {
    url = "https://github.com/shugotekitten/opendeck-ampgd6/releases/download/0.2.2/opendeck-ampgd6.plugin.zip";
    hash = "sha256-t9WcxbWNeALMJJs+zGaV7w9DdiH7owASbsUeJgfk/Sw=";
  };

  dontConfigure = true;
  dontBuild = true;

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ glibc ];

  installPhase = ''
    runHook preInstall
    plugin="$out/st.lynx.plugins.opendeck-ampgd6.sdPlugin"
    mkdir -p "$plugin"
    # fetchzip strips the archive's single top-level directory, so re-create it.
    cp -r ./* "$plugin"/
    chmod +x "$plugin/opendeck-ampgd6-linux"
    # Only the Linux binary is any use here.
    rm -f "$plugin/opendeck-ampgd6-mac" "$plugin/opendeck-ampgd6-win.exe"
    runHook postInstall
  '';

  meta = {
    description = "Unofficial OpenDeck plugin for the FIFINE Ampligame D6";
    homepage = "https://github.com/shugotekitten/opendeck-ampgd6";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
