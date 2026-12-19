{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

# bfd — an fd-compatible file finder written in safe Blood.
# Same repack approach as bgrep.nix: prebuilt release tarball + patched ELF.
stdenv.mkDerivation (finalAttrs: {
  pname = "bfd";
  version = "0.1.2";

  # x86-64-v3 build; use "linux-x86_64-baseline" for pre-AVX2 CPUs.
  src = fetchurl {
    url = "https://blood-lang.org/releases/bfd/v${finalAttrs.version}/bfd-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-a2pOd/IzvVFAb32MFHZF2OnW5PPOQuUkPV3HF0io4es=";
  };

  strictDeps = true;
  sourceRoot = ".";
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall

    install -Dm755 bfd $out/bin/bfd
    install -Dm644 LICENSE $out/share/licenses/bfd/LICENSE
    install -Dm644 UNICODE-LICENSE.txt $out/share/licenses/bfd/UNICODE-LICENSE.txt
    install -Dm644 README.md $out/share/doc/bfd/README.md

    runHook postInstall
  '';

  meta = {
    description = "fd-compatible parallel file finder written in safe Blood";
    homepage = "https://blood-lang.org/bfd.html";
    license = lib.licenses.mit;
    mainProgram = "bfd";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
