{
  description = "Python DevShell";

  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        dfindexeddb = pkgs.python312Packages.buildPythonPackage {
          pname = "dfindexeddb";
          version = "4.1.7";
          format = "pyproject";

          build-system = with pkgs.python312Packages; [
            setuptools
            setuptools-scm
          ];

          dependencies = with pkgs.python312Packages; [
            zstd
            python-snappy
          ];

          pythonRelaxDeps = true;

          src = pkgs.fetchFromGitHub {
            owner = "google";
            repo = "dfindexeddb";
            rev = "20241105";
            hash = "sha256-wdm+taMP22Lss4xaNObBLRooYefDXUZKniowNxOQLsQ=";
          };
        };
      in
      {
        packages.default = dfindexeddb;
        devShells = {
          default = pkgs.mkShell {
            packages = [
              pkgs.pyright
              dfindexeddb
              pkgs.python312
            ];
          };
        };
      }
    );
}
