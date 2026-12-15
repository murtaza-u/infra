{ pkgs }:

let
  src = pkgs.fetchFromGitHub {
    owner = "int128";
    repo = "kubelogin";
    rev = "v1.36.5";
    sha256 = "sha256-51OQgZcwF7urlKS2RMihTlSSUGgrGxSIcBTF/esZTEo=";
  };

  patchedSrc = pkgs.stdenv.mkDerivation {
    name = "kubelogin-patched";
    inherit src;
    patches = [ ./override-oidc-issuer-flag-v1.36.5.patch ];
    phases = [ "unpackPhase" "patchPhase" "installPhase" ];
    installPhase = ''
      mkdir -p $out
      cp -r . $out/
    '';
  };
in
pkgs.buildGoModule {
  pname = "kubelogin";
  version = "v1.36.5-override-oidc-issuer-flag";
  src = patchedSrc;
  vendorHash = "sha256-gXQ63DExnVwcQDaC3jZOHasmbkD8Vkb6w4hW7zQMU+Q=";
  subPackages = [ "." ];
  doCheck = true;
  postInstall = ''
    ln -s $out/bin/kubelogin $out/bin/kubectl-oidc_login
  '';
}
