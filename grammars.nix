{
  lib,
  runCommand,
  removeReferencesTo,
  pkgs,
  tree-sitter-grammars,
  includeGrammarIf ? _: true,
  grammarOverlays ? [ ],
  lockedGrammars ? lib.importJSON ./grammars.json,
}:
let
  lockedVersionsOverlay =
    final: prev:
    lib.mapAttrs (
      drvName: grammar:
      let
        lockedGrammar = lockedGrammars.${lib.removePrefix "tree-sitter-" drvName};
      in
      (prev.${drvName}.override {
        location = lockedGrammar.subpath;
      }).overrideAttrs
        {
          version = lib.sources.shortRev lockedGrammar.nurl.args.rev;
          src = (pkgs.${lockedGrammar.nurl.fetcher} lockedGrammar.nurl.args);
        }
    ) prev;

  defaultGrammarsOverlay = final: prev: {
    tree-sitter-agda = prev.tree-sitter-agda.override {
      excludeBrokenTreeSitterJson = false;
    };
    tree-sitter-beancount = prev.tree-sitter-beancount.override {
      excludeBrokenTreeSitterJson = false;
    };
    tree-sitter-git-rebase = prev.tree-sitter-git-rebase.overrideAttrs {
      dontPatch = true;
    };
    tree-sitter-glimmer = prev.tree-sitter-glimmer.override {
      excludeBrokenTreeSitterJson = false;
    };
    tree-sitter-janet-simple = prev.tree-sitter-janet-simple.override {
      excludeBrokenTreeSitterJson = false;
    };
    tree-sitter-qmljs = prev.tree-sitter-qmljs.overrideAttrs {
      dontCheckForBrokenSymlinks = true;
    };
    tree-sitter-sql = prev.tree-sitter-sql.override {
      generate = false;
    };
    tree-sitter-strace = prev.tree-sitter-strace.override {
      excludeBrokenTreeSitterJson = false;
    };
    tree-sitter-tact = prev.tree-sitter-tact.override {
      excludeBrokenTreeSitterJson = false;
    };
    tree-sitter-vue = prev.tree-sitter-vue.override {
      excludeBrokenTreeSitterJson = false;
    };
    tree-sitter-wit = prev.tree-sitter-wit.override {
      excludeBrokenTreeSitterJson = false;
    };
    tree-sitter-yuck = prev.tree-sitter-yuck.override {
      excludeBrokenTreeSitterJson = false;
    };
    tree-sitter-haskell = prev.tree-sitter-haskell.overrideAttrs (oldAttrs: {
      # Avoid GCC 16 heap corruption in the pinned Haskell scanner.
      # https://github.com/NixOS/nixpkgs/issues/569011
      # Remove once both Helix and Steelix include the grammar update:
      # https://github.com/helix-editor/helix/pull/16331
      env = oldAttrs.env // {
        NIX_CFLAGS_COMPILE = (oldAttrs.env.NIX_CFLAGS_COMPILE or "") + " -fno-strict-aliasing";
      };
    });
  };

  # Same as nixpkgs' helix, plus `includeGrammarIf` (matched on helix's grammar name)
  helixTreeSitterGrammars =
    lib.filterAttrs
      (
        drvName: grammar:
        lib.hasAttr (lib.removePrefix "tree-sitter-" drvName) lockedGrammars
        && includeGrammarIf { name = grammar.language; }
      )
      (
        tree-sitter-grammars.overrideScope (
          lib.composeManyExtensions (
            [
              lockedVersionsOverlay
              defaultGrammarsOverlay
            ]
            ++ grammarOverlays
          )
        )
      );
in
runCommand "helix-grammars"
  {
    passthru = {
      tree-sitter-grammars = helixTreeSitterGrammars;
      names = lib.mapAttrsToList (_: grammar: grammar.language) helixTreeSitterGrammars;
    };
  }
  (
    lib.concatMapAttrsStringSep "\n" (_: grammar: ''
      install -D ${grammar}/parser $out/${grammar.language}.so
      ${lib.getExe removeReferencesTo} -t ${grammar} $out/${grammar.language}.so
    '') helixTreeSitterGrammars
  )
