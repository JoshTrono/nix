
{
  # keep-sorted start
  fetchurl,
  lib,
  libarchive,
  stdenv,
  pkgs,
  writers,
  nvidiaSupport ? false,
  # keep-sorted end

  # What the kernel is built with; NixOS checks it before enabling
  # options that depend on it.
  features ? {
    efiBootStub = true;
    ia32Emulation = true;
  },
  ...
}:

let
  sources = lib.importJSON ./sources.json;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ublue-kernel";

  version =
    "${finalAttrs.passthru.modDirVersion}"
    + lib.optionalString nvidiaSupport "-nvidia-${sources.nvidia.version}";

  srcs =
    let
      fetchLayer =
        image: digest:
        fetchurl {
          name = "${image}.tar.gz";
          url = "https://ghcr.io/v2/ublue-os/${image}/blobs/sha256:${digest}";
          sha256 = digest;
          curlOptsList = [
            "--header"
            "Authorization: Bearer QQ=="
          ];
        };
    in
    [
      (fetchLayer "akmods" sources.kernel.layerDigest)
    ]
    ++ lib.optionals nvidiaSupport [
      (fetchLayer "akmods-nvidia-open" sources.nvidiaModules.layerDigest)
    ];

  sourceRoot = ".";

  outputs = [ "out" ] ++ lib.optionals nvidiaSupport [ "nvidia" ];

  nativeBuildInputs = [
    libarchive
    pkgs.kmod
  ];

  installPhase = ''
    runHook preInstall

    release=${finalAttrs.passthru.modDirVersion}
    modules=lib/modules/$release

    # Extract the Fedora kernel RPMs.
    bsdtar --extract --file kernel-rpms/kernel-core-$release.rpm
    bsdtar --extract --file kernel-rpms/kernel-modules-$release.rpm

    # Install the kernel image and configuration.
    install -D --mode=644 "$modules/vmlinuz" "$out/${finalAttrs.passthru.target}"
    install -D --mode=644 "$modules/config" "$out/config"

    # Copy the complete kernel module tree, including metadata.
    mkdir --parents "$out/$modules"
    cp --archive "$modules/." "$out/$modules/"

    # depmod doesn't match paths with '..' (the amdgpu display tests).
    sed --in-place --regexp-extended ':a; s|[^/]+/\.\./||; ta' \
      "$out/$modules/modules.order"

    # Keep the signed modules intact.
    touch "$out/$modules/modules.cer"

    # Generate module dependency and alias indexes.
    depmod -b "$out" "$release"

    ${lib.optionalString nvidiaSupport ''
      # Extract the NVIDIA kernel module RPM.
      bsdtar --extract --file rpms/kmods/kmod-nvidia-${finalAttrs.passthru.modDirVersion}-${sources.nvidia.version}-*.rpm

      # Copy NVIDIA modules into their separate output.
      mkdir --parents "$nvidia/$modules"
      cp --recursive "$modules/extra/nvidia" "$nvidia/$modules"

      # Preserve the module signing markers.
      for module in "$nvidia/$modules"/nvidia/*.ko.xz; do
        if [ -f "$module" ]; then
          touch "''${module%.xz}.cer"
        fi
      done

      # Generate dependency and alias indexes for NVIDIA modules.
      depmod -b "$nvidia" "$release"
    ''}

    runHook postInstall
  '';

  # Keep the signed modules intact.
  dontStrip = true;
  dontPatchELF = true;

  passthru = {
    inherit features stdenv;

    # Compatibility attributes used by linuxPackagesFor and
    # external kernel-module derivations.
    commonMakeFlags = pkgs.linuxPackages.kernel.commonMakeFlags;
    moduleBuildDependencies = pkgs.linuxPackages.kernel.moduleBuildDependencies;

    modDirVersion = sources.kernel.version;

    target = "bzImage";

    buildDTBs = false; # hardware.deviceTree.enable defaults to it

    kernelAtLeast = lib.versionAtLeast sources.kernel.version;
    kernelOlder = lib.versionOlder sources.kernel.version;

    configfile = "${finalAttrs.finalPackage}/config";

    # The systemd initrd includes kmod only for kernels with modules.
    config = {
      isSet = option: option == "MODULES";
      isYes = option: option == "MODULES";
    };

    updateScript = writers.writePython3 "update-ublue-kernel" {
      doCheck = false; # treefmt lints the script with ruff
    } (builtins.readFile ./update-ublue-kernel.py);
  }
  // lib.optionalAttrs nvidiaSupport {
    nvidiaSource = sources.nvidia;
  };

  meta = {
    description = "Kernel and modules signed by Universal Blue";
    homepage = "https://github.com/ublue-os/akmods";

    license = lib.licenses.gpl2Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];

    platforms = [ "x86_64-linux" ];
  };
})
