{
  description = "XMRig Declarative Static Build";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      packages.${system} = {
        portable = pkgs.pkgsStatic.xmrig.overrideAttrs (oldAttrs: {
          pname = "xmrig-static-portable";
          cmakeFlags = (oldAttrs.cmakeFlags or []) ++ [
            "-DBUILD_STATIC=ON"
          ];
        });
      # Tambahkan blok ini di bawah blok packages.${system} pada flake.nix
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          self.packages.${system}.native
          pkgs.binutils
        ];
      };
        native = pkgs.pkgsStatic.xmrig.overrideAttrs (oldAttrs: {
          pname = "xmrig-static-native";
          NIX_ENFORCE_NO_NATIVE = 0;
          NIX_CFLAGS_COMPILE = (oldAttrs.NIX_CFLAGS_COMPILE or "") + " -O3 -march=native";
          cmakeFlags = (oldAttrs.cmakeFlags or []) ++ [
            "-DBUILD_STATIC=ON"
          ];
        });
        default = self.packages.${system}.portable;
      };
    };
}
