{
  fetchurl,
  lib,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation {
  pname = "ublue-kernel-signing-cert";
  version = "2024-07-11";

  src = fetchurl {
    url = "https://github.com/ublue-os/akmods/raw/20fce9fe76de494ff901f017a50d6f4dfc1661e0/certs/public_key.der";
    hash = "sha256-TlxoR0yxM/2JhNlZl2LOzpEAw+bNipcJrqq9hd2ecNE=";
  };

  dontUnpack = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    install -D --mode=644 $src $out/ublue-kernel-signing.der
    runHook postInstall
  '';

  meta = {
    description = "Universal Blue kernel signing certificate for Secure Boot MOK enrollment";
    homepage = "https://github.com/ublue-os/akmods/tree/main/certs";
    platforms = lib.platforms.all;
  };
}
