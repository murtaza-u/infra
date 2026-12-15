{
  description = "Self-hosted adventures, experiments, fun.";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    unstable-nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    copyparty.url = "github:9001/copyparty/v1.20.29";
    flake-registry = {
      url = "github:nixos/flake-registry";
      flake = false;
    };
    flake-utils.url = "github:numtide/flake-utils";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko?ref=v1.13.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-anywhere = {
      url = "github:nix-community/nixos-anywhere/1.14.0";
      inputs = {
        nixpkgs.follows = "unstable-nixpkgs";
        nixos-stable.follows = "nixpkgs";
        disko.follows = "disko";
      };
    };
  };
  outputs = { nixpkgs, flake-utils, ... }@inputs:
    let
      mkSystem = import ./nixos/lib/mksystem.nix {
        inherit nixpkgs inputs;
      };
    in
    flake-utils.lib.eachDefaultSystem
      (system:
        let
          pkgs = import nixpkgs { inherit system; };
          unstable = import inputs.unstable-nixpkgs { inherit system; };
        in
        {
          formatter = pkgs.nixpkgs-fmt;
          devShells = {
            default = pkgs.mkShell {
              packages = with unstable; [
                nixd
                nixpkgs-fmt
                tflint
                tfsec
                sops
                ssh-to-age
                yamlfmt
                yamllint
                yaml-language-server
                kubectl
                fluxcd
                kubernetes-helm
                kustomize
                kubeseal
                oci-cli
                terraform-ls
                opentofu
                jq
                openssl
                inputs.nixos-anywhere.packages.${system}.nixos-anywhere
                (import ./hack/kubelogin { pkgs = unstable; })
              ];
            };
          };
        }
      )
    //
    {
      nixosConfigurations = {
        srv-oci-0 = mkSystem "srv-oci-0" rec {
          system = "aarch64-linux";
          pkgs = import nixpkgs { inherit system; };
          unstable = import inputs.unstable-nixpkgs { inherit system; };
        };
        srv-oci-1 = mkSystem "srv-oci-1" rec {
          system = "aarch64-linux";
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ inputs.copyparty.overlays.default ];
          };
          unstable = import inputs.unstable-nixpkgs { inherit system; };
        };
        srv-onprem-0 = mkSystem "srv-onprem-0" rec {
          system = "x86_64-linux";
          pkgs = import nixpkgs {
            inherit system;
            config.permittedInsecurePackages = [
              "dotnet-sdk-6.0.428"
              "aspnetcore-runtime-6.0.36"
            ];
          };
        };
      };
    };
}
