# devshells/default.nix — language shells + composite shells in one table.
_: {
  perSystem =
    { pkgs, ... }:
    let
      mkFishShell =
        packages:
        pkgs.mkShell {
          inherit packages;
          shellHook = ''
            exec fish
          '';
        };

      single = {
        backend = mkFishShell (
          with pkgs;
          [
            jdk
            maven
            go
            rustc
            cargo
            python3
            python3Packages.pip
            docker-compose
            kubectl
            jq
            yq
            grpcurl
            postgresql
            redis
          ]
        );

        devops = mkFishShell (
          with pkgs;
          [
            docker-compose
            kubectl
            k9s
            ansible
            hcloud
            ssm-session-manager-plugin
          ]
        );

        go = mkFishShell (
          with pkgs;
          [
            go
            gopls
            golangci-lint
            gotools
          ]
        );

        java = mkFishShell (
          with pkgs;
          [
            jdk
            maven
            gradle
            spring-boot-cli
            jdt-language-server
          ]
        );

        python = mkFishShell (
          with pkgs;
          [
            python3
            python3Packages.pip
            python3Packages.virtualenv
            poetry
            ruff
            basedpyright
          ]
        );

        rust = mkFishShell (
          with pkgs;
          [
            rustc
            cargo
            clippy
            rust-analyzer
            rustfmt
            cargo-tauri
          ]
        );

        web = mkFishShell (
          with pkgs;
          [
            typescript
            typescript-language-server
            tailwindcss-language-server
            prettierd
            eslint_d
            prisma
          ]
        );
      };

      composite =
        names:
        pkgs.mkShell {
          inputsFrom = map (name: single.${name}) names;
          shellHook = ''
            exec fish
          '';
        };

      default = mkFishShell (
        with pkgs;
        [
          ripgrep
          fd
          jq
          yq
          just
          nix-output-monitor
          nix-tree
          delta
          nixd
          statix
          deadnix
          nixfmt
          treefmt
          nh
        ]
      );
    in
    {
      devShells = single // {
        inherit default;

        all = composite (builtins.attrNames single);
        fullstack = composite [
          "web"
          "rust"
          "go"
          "java"
          "backend"
        ];
        data = composite [
          "python"
          "go"
        ];
        cloud = composite [
          "devops"
          "go"
        ];
      };
    };
}
