{
  chromedriver,
  chromium,
  elmPackages,
  esbuild,
  lib,
  python3,
  stdenvNoCC,
  tailwindcss_4,
}:

stdenvNoCC.mkDerivation {
  pname = "elm-chadcn";
  version = (builtins.fromJSON (builtins.readFile ./elm.json)).version;

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./browser-tests
      ./check.sh
      ./elm.json
      ./src
      ./tests
    ];
  };

  nativeBuildInputs = [
    chromedriver
    chromium
    elmPackages.elm
    elmPackages.elm-format
    elmPackages.elm-test
    esbuild
    python3
    tailwindcss_4
  ];

  postConfigure = elmPackages.fetchElmDeps {
    elmPackages = import ./elm-srcs.nix;
    elmVersion = "0.19.1";
    registryDat = ./registry.dat;
  };

  buildPhase = ''
    runHook preBuild
    elm make --docs=docs.json
    runHook postBuild
  '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck
    export HOME=$TMPDIR
    ELM_CHADCN_SKIP_BROWSER=1 ./check.sh
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp docs.json elm.json $out/
    cp -R src $out/
    runHook postInstall
  '';
}
