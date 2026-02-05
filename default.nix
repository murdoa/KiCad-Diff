# Standalone Nix expression for non-flake users
# Usage: nix-build or nix-env -f default.nix -i
{ pkgs ? import <nixpkgs> {} }:

let
  python = pkgs.python311;
in
python.pkgs.buildPythonApplication {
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

  buildInputs = [
    pkgs.kicad
  ];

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

  doCheck = false;

  meta = with pkgs.lib; {
    description = "Visual diff tool for KiCad PCB files";
    homepage = "https://github.com/Gasman2014/KiCad-Diff";
    license = licenses.mit;
    platforms = platforms.unix;
    mainProgram = "kidiff";
  };
}
