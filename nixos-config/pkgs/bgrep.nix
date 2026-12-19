{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

# bgrep — a ripgrep-compatible searcher written in safe Blood.
# Upstream ships static-ish glibc binaries (needs glibc >= 2.34), so we just
# repack the release tarball and patch the ELF interpreter.
#
# Bump: change `version`, then `nix-prefetch-url <url>` (or run the update
# helper below) for the new `hash`.
stdenv.mkDerivation (finalAttrs: {
  pname = "bgrep";
  version = "0.1.7";

  # linux-x86_64 is the x86-64-v3 build (AVX2/BMI2 — fine on Zen3+).
  # Swap the suffix for "linux-x86_64-baseline" on older CPUs.
  src = fetchurl {
    url = "https://blood-lang.org/releases/bgrep/v${finalAttrs.version}/bgrep-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-WGzd0tvFQRfO1mp5vACZGlr46/N5Zq4tAcUuzSInaf4=";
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

    install -Dm755 bgrep $out/bin/bgrep
    install -Dm644 LICENSE $out/share/licenses/bgrep/LICENSE
    install -Dm644 UNICODE-LICENSE.txt $out/share/licenses/bgrep/UNICODE-LICENSE.txt
    install -Dm644 README.md $out/share/doc/bgrep/README.md

    runHook postInstall
  '';

  meta = {
    description = "ripgrep-compatible code searcher written in safe Blood";
    homepage = "https://blood-lang.org/bgrep.html";
    license = lib.licenses.mit;
    mainProgram = "bgrep";
    # Only the listed tarball targets are supported.
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
