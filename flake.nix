{
  description = "Visual diff tool for KiCad PCB files";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        python = pkgs.python311;
        kicad = pkgs.kicad-small;

        # Common dependency lists
        runtimeDeps = [
          pkgs.git
          pkgs.subversion
          pkgs.fossil
          pkgs.diffutils
          kicad
        ];

        pythonRuntimeDeps = [
          # wxpython is optional - only needed for GUI features
          # (file picker and commit selection dialog)
          # If you provide PCB path and commit hashes via CLI, it's not needed
          python.pkgs.kicad
        ] ++ pkgs.lib.optionals pkgs.stdenv.isDarwin [
          python.pkgs.pexpect
        ];

        pythonBuildDeps = with python.pkgs; [
          setuptools
          wheel
        ];

        pythonDevDeps = with python.pkgs; [
          pytest
          pytest-cov
          black
          ruff
          mypy
        ] ++ [
          pkgs.uv
        ];

        kicad-diff = python.pkgs.buildPythonApplication {
          pname = "kicad-diff";
          version = "2.0.0";

          src = ./.;

          format = "pyproject";

          nativeBuildInputs = pythonBuildDeps;
          propagatedBuildInputs = pythonRuntimeDeps;
          buildInputs = [ kicad ];

          postInstall = ''
            for prog in $out/bin/*; do
              wrapProgram $prog \
                --prefix PATH : ${pkgs.lib.makeBinPath runtimeDeps} \
                --prefix PYTHONPATH : ${kicad}/lib/python${python.pythonVersion}/site-packages
            done
          '';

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

        devShells.default = pkgs.mkShell {
          buildInputs = [ python ] ++ runtimeDeps ++ pythonRuntimeDeps ++ pythonBuildDeps ++ pythonDevDeps;

          shellHook = ''
            echo "KiCad-Diff development environment (no GUI)"
            echo "Python: $(python --version)"
            echo "KiCad: $(kicad-cli version 2>/dev/null || echo 'kicad-cli not available')"
            echo ""
            echo "Available commands:"
            echo "  pip install -e .          - Install in editable mode"
            echo "  pytest                    - Run tests"
            echo "  black kidiff/             - Format code"
            echo "  ruff check kidiff/        - Lint code"
            echo ""
            echo "Note: This shell does NOT include wxPython."
            echo "For GUI development, use: nix develop .#gui"
            echo ""

            export PYTHONPATH="${kicad}/lib/python${python.pythonVersion}/site-packages:$PYTHONPATH"
          '';
        };

        devShells.gui = pkgs.mkShell {
          buildInputs = [ python ] ++ runtimeDeps ++ pythonRuntimeDeps ++ pythonBuildDeps ++ pythonDevDeps ++ [
            python.pkgs.wxpython
          ];

          shellHook = ''
            echo "KiCad-Diff development environment (with GUI/wxPython)"
            echo "Python: $(python --version)"
            echo "KiCad: $(kicad-cli version 2>/dev/null || echo 'kicad-cli not available')"
            echo ""
            echo "Available commands:"
            echo "  pip install -e '.[gui]'   - Install with GUI support"
            echo "  pytest                    - Run tests"
            echo "  black kidiff/             - Format code"
            echo "  ruff check kidiff/        - Lint code"
            echo ""
            echo "wxPython is available for GUI testing."
            echo ""

            export PYTHONPATH="${kicad}/lib/python${python.pythonVersion}/site-packages:$PYTHONPATH"
          '';
        };

        apps = {
          default = {
            type = "app";
            program = "${kicad-diff}/bin/kidiff";
          };

          kidiff = {
            type = "app";
            program = "${kicad-diff}/bin/kidiff";
          };

          plot_kicad_pcb = {
            type = "app";
            program = "${kicad-diff}/bin/plot_kicad_pcb";
          };
        };
      }
    ) // {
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
