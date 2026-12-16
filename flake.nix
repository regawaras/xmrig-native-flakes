{
  description = "XMRig Declarative Static Build";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      # Opsi A: Untuk build portable standar
      pkgs = import nixpkgs { inherit system; };

      # Opsi B: Mengoptimalkan seluruh paket & dependensi statis untuk CPU lokal (GCC)
      pkgsNative = import nixpkgs {
        inherit system;
        config = {
          replaceStdenv = { pkgs }: pkgs.impureUseNativeOptimizations pkgs.stdenv;
        };
      };
    in
    {
      packages.${system} = {
        portable = pkgs.pkgsStatic.xmrig.overrideAttrs (oldAttrs: {
          pname = "xmrig-static-portable";
          cmakeFlags = (oldAttrs.cmakeFlags or [ ]) ++ [
            "-DBUILD_STATIC=ON"
          ];
        });

        native = pkgsNative.pkgsStatic.xmrig.overrideAttrs (oldAttrs: {
          pname = "xmrig-static-native";
          NIX_ENFORCE_NO_NATIVE = 0;
          NIX_CFLAGS_COMPILE = (oldAttrs.NIX_CFLAGS_COMPILE or "") + " -O3 -march=native -mtune=native";
          cmakeFlags = (oldAttrs.cmakeFlags or [ ]) ++ [
            "-DBUILD_STATIC=ON"
            "-DWITH_HWLOC=ON"
          ];
        });

        default = self.packages.${system}.portable;
      };

      # Pindahkan devShells keluar dari blok packages
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          self.packages.${system}.native
          pkgs.binutils
        ];
      };
    };
}
