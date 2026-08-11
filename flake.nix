{
  description = "Reusable shadcn UI components for Elm applications";

  inputs.nixpkgs.url = "nixpkgs/nixos-26.05";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      package = pkgs.callPackage ./package.nix { };
    in
    {
      checks.${system}.default = package;

      devShells.${system}.default = pkgs.mkShell {
        inputsFrom = [ package ];
        FONTCONFIG_FILE = pkgs.makeFontsConf {
          fontDirectories = [ pkgs.dejavu_fonts ];
        };
        packages = [
          pkgs.elm2nix
          pkgs.nixfmt
        ];
      };

      formatter.${system} = pkgs.nixfmt;

      packages.${system}.default = package;
    };
}
