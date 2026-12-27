{
  lib,
  stdenvNoCC,
  mkWest2nixHook,
  zephyrTools,
  board ? "qemu_cortex_m3",
}:
stdenvNoCC.mkDerivation {
  name = "zephyr-hello";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./.west/config
      ./CMakeLists.txt
      ./prj.conf
      ./src
      ./west.yaml
    ];
  };

  nativeBuildInputs = zephyrTools ++ [ (mkWest2nixHook { manifest = ./west2nix.toml; }) ];

  dontUseCmakeConfigure = true;
  dontUseNinjaBuild = true;
  dontUseWestConfigure = true;

  westBuildFlags = [
    "-b"
    board
    "--"
    # west.yaml の revision と揃える
    "-D"
    "BUILD_VERSION=v4.5.1"
  ];

  installPhase = ''
    runHook preInstall
    install -Dm644 -t $out build/zephyr/zephyr.elf
    runHook postInstall
  '';

  dontFixup = true;

  meta.license = lib.licenses.asl20;
}
