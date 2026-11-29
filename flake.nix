{
  description = "oceanicc's custom fork of helix";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin" ];
      eachSystem = nixpkgs.lib.genAttrs systems;
      gitRev = self.rev or self.dirtyRev or null;
      mk = pkgs: pkgs.callPackage ./default.nix { inherit gitRev; };
    in
    {
      packages = eachSystem (s: rec {
        helix = mk nixpkgs.legacyPackages.${s};
        default = helix;
      });
      overlays.default = final: _: { helix = mk final; };
    };
}
