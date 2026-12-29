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
              rev = "15be5edee342d89a7198ed619552c0908845680a";
              hash = "sha256-h6aiN7b7MFikCS2ZYbMrmzcrYcchxTwQF9kqH+lntYk=";
            };
            cargoHash = "sha256-YqaEXSBloxQdgoNuCN7XsaQFiOVzwTHkjVSM8kUiQF4=";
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
