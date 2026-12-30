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
              rev = "5a916a4e9bb15e767af4249d07a9f7cfc15553ad";
              hash = "sha256-jsee34u2+t1xXGFqGDfggiRtUdx1t3LISWSVfC1+3II=";
            };
            cargoHash = "sha256-rgME5nYdswgfzKj447WesVXK1aIqAtfYm2fifW00ADg=";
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
