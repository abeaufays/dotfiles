{
  description = "Base packages, extensible for macos or linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    in
    {
      packages = nixpkgs.lib.genAttrs systems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          platformFile = if pkgs.stdenv.hostPlatform.isDarwin then ./macos.nix else ./linux.nix;
        in
        {
          default = pkgs.buildEnv {
            name = "personal-packages";
            paths = (import ./base.nix { inherit pkgs; })
              ++ (import platformFile { inherit pkgs; });
          };
        });
    };
}
