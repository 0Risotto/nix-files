# lib/nixpkgs.nix — shared nixpkgs policy for NixOS modules and standalone HM.
{
  config = {
    allowUnfree = true;

    # Ryoku's ryoku-nix-apps Python env pulls tree-sitter-grammars -> tree-sitter-config,
    # whose build-time codegen still uses datamodel-code-generator. nixpkgs marks it
    # broken only because its `isort<9` bound conflicts with isort 9; relax the bound.
    problems.handlers.datamodel-code-generator.broken = "warn";
  };

  overlays = [
    (_final: prev: {
      python3 =
        (prev.python3.override {
          packageOverrides = _pyFinal: pyPrev: {
            datamodel-code-generator = pyPrev.datamodel-code-generator.overridePythonAttrs (old: {
              pythonRelaxDeps = (old.pythonRelaxDeps or [ ]) ++ [ "isort" ];
              doCheck = false;
            });
          };
        }).overrideAttrs
          (old: {
            # Python's Doc/conf.py gives a path relative to Doc/ for html_search_scorer;
            # Sphinx 9.2 resolves it against the build cwd, so run Sphinx inside Doc/.
            passthru = (old.passthru or { }) // {
              doc = old.passthru.doc.overrideAttrs (_: {
                sphinxRoot = ".";
                preBuildSphinx = "cd Doc";
              });
            };
          });
    })
  ];
}
