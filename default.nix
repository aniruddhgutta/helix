{
  lib,
  rustPlatform,
  callPackage,
  runCommand,
  symlinkJoin,
  makeBinaryWrapper,
  installShellFiles,
  git,
  formats,
  gitRev ? null,
  version ? "2026-11-29",
  grammarOverlays ? [ ],
  includeGrammarIf ? _: true,
}:
let
  fs = lib.fileset;
  readTOML = f: with builtins; fromTOML (readFile f);
  cargoTOML = readTOML ./helix-term/Cargo.toml;
  wsTOML = readTOML ./Cargo.toml;

  src = fs.difference (fs.gitTracked ./.) (
    fs.unions [
      ./.envrc
      ./rustfmt.toml
      ./screenshot.png
      ./book
      ./docs
      ./languages.toml
      (fs.fileFilter (file: lib.strings.hasInfix ".git" file.name) ./.)
      (fs.fileFilter (file: file.hasExt "svg") ./.)
      (fs.fileFilter (file: file.hasExt "md") ./.)
      (fs.fileFilter (file: file.hasExt "nix") ./.)
    ]
  );

  # Remove the grammars built in `grammars.nix` from the languages.toml during
  # the build. Anything else is kept in for the user to build with `hx -g`
  languages_all = readTOML ./languages.toml;
  languages_min = (formats.toml { }).generate "helix-languages.toml" (
    (builtins.removeAttrs languages_all [ "grammar" ])
    // {
      grammar = builtins.filter (g: !builtins.elem g.name grammars.names) languages_all.grammar;
    }
  );

  grammars = callPackage ./grammars.nix { inherit grammarOverlays includeGrammarIf; };

  # Layout follows nixpkgs: `helix-unwrapped` is its own package, `helix-runtime`
  # holds the grammars and queries, and `helix` wraps `hx` with HELIX_RUNTIME.
  runtimeDir = runCommand "helix-runtime" { } ''
    mkdir -p $out
    ln -s ${grammars} $out/grammars
    cp -r --no-preserve=mode ${helix-unwrapped.src}/runtime/queries $out
  '';

  helix-unwrapped = rustPlatform.buildRustPackage (
    finalAttrs:
    let
      # Everything in runtime/ that is not grammars or queries (themes, tutor, ...)
      defaultRuntimeDir = runCommand "helix-default-runtime" { } ''
        cp -r --no-preserve=mode ${finalAttrs.src}/runtime $out
        rm -rf $out/grammars $out/queries
      '';
    in
    {
      pname = "helix-unwrapped";
      inherit version;
      src = fs.toSource {
        root = ./.;
        fileset = src;
      };

      HELIX_DEFAULT_RUNTIME = defaultRuntimeDir;

      cargoLock = {
        lockFile = ./Cargo.lock;
        # This is not allowed in nixpkgs but is very convenient here: it allows us to
        # avoid specifying `outputHashes` here for any git dependencies we might take
        # on temporarily.
        allowBuiltinFetchGit = true;
      };

      postPatch = ''
        cp -v ${languages_min} languages.toml
      '';

      nativeBuildInputs = [
        installShellFiles
        git
      ];

      buildType = "release";

      # Helix attempts to reach out to the network and get the grammars. Nix doesn't allow this.
      HELIX_DISABLE_AUTO_GRAMMAR_BUILD = "1";
      # So Helix knows what rev it is.
      HELIX_NIX_BUILD_REV = gitRev;

      doCheck = false;
      strictDeps = true;

      # Get all the application stuff in the output directory.
      postInstall = ''
        mkdir -p $out/lib
        installShellCompletion ${./contrib/completion}/hx.{bash,fish,zsh}
        mkdir -p $out/share/{applications,icons/hicolor/{256x256,scalable}/apps}
        cp ${./contrib/Helix.desktop} $out/share/applications/Helix.desktop
        cp ${./logo.svg} $out/share/icons/hicolor/scalable/apps/helix.svg
        cp ${./contrib/helix.png} $out/share/icons/hicolor/256x256/apps/helix.png
      '';

      meta = {
        inherit (wsTOML.workspace.package) homepage;
        inherit (cargoTOML.package) description;
        mainProgram = cargoTOML.package.default-run;
        license = lib.licenses.mpl20;
      };
    }
  );
in
symlinkJoin {
  pname = "helix";
  inherit version;

  paths = [ helix-unwrapped ];
  nativeBuildInputs = [ makeBinaryWrapper ];

  postBuild = ''
    wrapProgram $out/bin/hx --set HELIX_RUNTIME "${runtimeDir}"
  '';

  passthru = {
    unwrapped = helix-unwrapped;
    runtime = runtimeDir;
    inherit grammars;
  };

  inherit (helix-unwrapped) meta;
}
