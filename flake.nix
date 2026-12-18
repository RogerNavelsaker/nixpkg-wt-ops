{
  description = "wt-ops: Parallel worktree hygiene and cleanup companion for /workspace/<owner>/<repo>/<branch>";

  nixConfig = {
    extra-substituters = [ "https://cache.nixos.org" "https://rogernavelsaker.cachix.org" ];
    extra-trusted-public-keys = [ "rogernavelsaker.cachix.org-1:n1DtzMNhA9Rz4Kg3xlXOi/KceULu8VrMbs9WXyMFQNQ=" ];
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      packagesFor = system:
        let
          pkgs = import nixpkgs { inherit system; };
          wt-ops = pkgs.rustPlatform.buildRustPackage {
            pname = "wt-ops";
            version = "0.1.0";
            src = pkgs.fetchFromGitHub {
              owner = "RogerNavelsaker";
              repo = "wt-ops";
              rev = "c13ad3f";
              hash = "sha256-kq3ADqgf84cF5Gfz2T8wCobALtOqg/Z6ITPZiTMd8UQ=";
            };
            cargoHash = "sha256-rE/AO/AR9sxHxn+D3Mrr75kNzSic3FIzlot8oZiRuEI=";
            meta = {
              description = "Parallel worktree hygiene and cleanup companion";
              license = with pkgs.lib.licenses; [ mit asl20 ];
              mainProgram = "wt-ops";
            };
          };
        in { inherit wt-ops; };
    in {
      packages = forAllSystems (system: packagesFor system // { default = (packagesFor system).wt-ops; });
      apps = forAllSystems (system: {
        default = { type = "app"; program = "${(packagesFor system).wt-ops}/bin/wt-ops"; };
        wt-ops = { type = "app"; program = "${(packagesFor system).wt-ops}/bin/wt-ops"; };
      });
      checks = forAllSystems (system: packagesFor system);
    };
}
