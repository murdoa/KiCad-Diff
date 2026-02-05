{
  description = "Visual diff tool for KiCad PCB files";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        python = pkgs.python311;

        kicad-diff = python.pkgs.buildPythonApplication {
          pname = "kicad-diff";
          version = "2.0.0";

          src = ./.;

          format = "pyproject";

          nativeBuildInputs = with python.pkgs; [
            setuptools
            wheel
          ];

          propagatedBuildInputs = with python.pkgs; [
            wxpython
          ] ++ pkgs.lib.optionals pkgs.stdenv.isDarwin [
            pexpect
          ];

          # Runtime dependencies
          buildInputs = [
            pkgs.kicad
          ];

          # Wrap the executables to include necessary paths
          postInstall = ''
            for prog in $out/bin/*; do
              wrapProgram $prog \
                --prefix PATH : ${pkgs.lib.makeBinPath [
                  pkgs.git
                  pkgs.subversion
                  pkgs.fossil
                  pkgs.diffutils
                  pkgs.kicad
                ]} \
                --prefix PYTHONPATH : ${pkgs.kicad}/lib/python${python.pythonVersion}/site-packages
            done
          '';

          # Skip tests for now (no test suite yet)
          doCheck = false;

          meta = with pkgs.lib; {
            description = "Visual diff tool for KiCad PCB files";
            homepage = "https://github.com/Gasman2014/KiCad-Diff";
            license = licenses.mit;
            maintainers = [ ];
            platforms = platforms.unix;
            mainProgram = "kidiff";
          };
        };

      in {
        packages = {
          default = kicad-diff;
          kicad-diff = kicad-diff;
        };

        # Development shell
        devShells.default = pkgs.mkShell {
          buildInputs = [
            python
            pkgs.kicad
            pkgs.git
            pkgs.subversion
            pkgs.fossil
            pkgs.diffutils
          ] ++ (with python.pkgs; [
            wxpython
            pexpect
            setuptools
            wheel
            pytest
            pytest-cov
            black
            ruff
            mypy
          ]);

          shellHook = ''
            echo "KiCad-Diff development environment"
            echo "Python: $(python --version)"
            echo "KiCad: $(kicad-cli version 2>/dev/null || echo 'kicad-cli not available')"
            echo ""
            echo "Available commands:"
            echo "  pip install -e .          - Install in editable mode"
            echo "  pytest                    - Run tests"
            echo "  black kidiff/             - Format code"
            echo "  ruff check kidiff/        - Lint code"
            echo ""

            # Add KiCad Python to path
            export PYTHONPATH="${pkgs.kicad}/lib/python${python.pythonVersion}/site-packages:$PYTHONPATH"
          '';
        };

        # Allow `nix run`
        apps.default = {
          type = "app";
          program = "${kicad-diff}/bin/kidiff";
        };

        apps.kidiff = {
          type = "app";
          program = "${kicad-diff}/bin/kidiff";
        };

        apps.plot_kicad_pcb = {
          type = "app";
          program = "${kicad-diff}/bin/plot_kicad_pcb";
        };
      }
    ) // {
      # NixOS module
      nixosModules.default = { config, lib, pkgs, ... }:
        with lib;
        let
          cfg = config.programs.kicad-diff;
        in {
          options.programs.kicad-diff = {
            enable = mkEnableOption "KiCad-Diff visual PCB diff tool";

            package = mkOption {
              type = types.package;
              default = self.packages.${pkgs.system}.default;
              defaultText = "self.packages.\${pkgs.system}.default";
              description = "The kicad-diff package to use";
            };
          };

          config = mkIf cfg.enable {
            environment.systemPackages = [ cfg.package ];
          };
        };
    };
}
