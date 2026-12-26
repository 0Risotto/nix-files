# nixos/ — layered NixOS + home-manager configuration

Dependencies point downward only: `hosts → profiles → modules → (lib, options) → data`.
Never import upward.

## Layers

| Layer | Path | Contract |
|---|---|---|
| data | `data/shared.nix`, `data/hosts/<host>.nix` | Pure data. No `config`/`lib`/`pkgs`, no conditionals, no host logic. |
| lib | `lib/keybinds.nix`, `lib/nixpkgs.nix` | Pure data + helpers. `keybinds.nix` holds the keybind table and renderers; `nixpkgs.nix` holds the shared allowUnfree/overlay policy. No `config`/`pkgs` (except the pure nixpkgs policy attrset). Imported directly by modules/flake modules. |
| options | `options/*.nix` | `my.*` option declarations only. One domain per file. No effects. |
| modules | `modules/nixos/{core,hardware,desktop,services}/*.nix`, `modules/home/{session,shell,desktop,editors,apps}/*.nix` | One capability per file. Plain NixOS or HM module; `nixos/` is system, `home/` is home-manager. Reads `config.my.*` / `my.*`; never references a host name or imports a sibling module. A module may be a directory with a `default.nix` plus its own data files (`modules/home/desktop/ryoku/`). |
| profiles | `profiles/<name>.nix` | Exports `{ nixos = <module>; home = <module>; }`. Imports modules and binds `my.*` flags. Add a file to add a composition. `profiles/default.nix` holds `baseNixos`/`baseHome`, the always-on modules. |
| hosts | `hosts/<host>.nix` | Sets `my.host = import ../data/hosts/<host>.nix` plus machine-only modules. No feature flags. |
| devshells | `devshells/default.nix` | One data table for single-language shells and composite shells. |

- Composition root: `flake-modules/hosts.nix` reads `my.host.profiles`, loads the matching
  `profiles/<name>.nix`, and wires the `home` halves into `home-manager.sharedModules`
  (NixOS) / `homeConfiguration` (standalone). Do not reference `config` from a module's
  `imports` — that causes infinite recursion; register modules in the composition root instead.
- Home-manager modules receive `my` via `extraSpecialArgs`.
- `lib/nixpkgs.nix` is the single source for `allowUnfree` and the Ryoku Python overlay; NixOS
  imports it in `modules/nixos/core/apps.nix` and standalone HM in `flake-modules/hosts.nix`.
- Host facts drive defaults: `my.hardware.nvidia` defaults to `my.host.gpu ? nvidiaBusId`.
- Display names are host facts (`my.host.displays.primary`/`.secondary`), not literals inside
  module config.
- The desktop profile composes **Ryoku on niri** (`modules/nixos/desktop/ryoku.nix`, gated by
  `my.desktop.ryoku`). Host overrides live in `modules/home/desktop/ryoku/`: static KDL/Lua/fish
  files next to `default.nix`, which substitutes the few host facts (`pkgs.replaceVars`) and writes
  them to `~/.config/niri/user.kdl`, `~/.config/niri/monitors_user.kdl`,
  `~/.config/hypr/user.lua` and `~/.config/fish/user.fish`. Ryoku's materializer seeds those
  files only when absent; `user.kdl`/`user.lua` are loaded last so their values win.
- **Keybinds live in `lib/keybinds.nix`**, one row per chord with both the niri action and the
  Hyprland expression. `modules/home/desktop/ryoku/default.nix` renders that table to
  `niri-binds.kdl` (included by `user.kdl`) and `hypr-binds.lua` (`dofile`'d by `user.lua`).
  Never hand-write binds in the `.kdl`/`.lua` files.

## Adding things

- **Module**: create `modules/nixos/<area>/<name>.nix` (system) or `modules/home/<area>/<name>.nix` (home-manager) as a plain module with a `my.*` gate if optional.
- **Profile**: create `profiles/<name>.nix` with `nixos`/`home` attrs, import its modules,
  set its flags. Then add the name to `profiles` in the host's `data/hosts/<host>.nix`.
- **Base module** (needed by every host): add it to `baseNixos`/`baseHome` in `profiles/default.nix`.
- **Keybind**: add one row to `lib/keybinds.nix`; set `niriChord`/`niriAction` and/or
  `hyprChord`/`hyprAction` (`hyprAction = null` unbinds a shipped chord). No other file changes.
- **Host fact**: add the field to both the `my.host` schema in `options/constants.nix` and
  `data/hosts/<host>.nix` (same for `my.constants`), then read it via `my.host.*`.
- **Host**: run `./bootstrap.sh`; it writes `data/hosts/<host>.nix` + `hosts/<host>.nix`.

## Commands

```sh
cd nixos
nix fmt                         # treefmt: nixfmt + deadnix
nix run nixpkgs#statix -- check .   # lint (from repo root: -- check ./nixos)
nix flake check                 # eval + statix + host/embedded-HM/standalone-HM builds
nix build .#nixosConfigurations.<host>.config.system.build.toplevel --no-link
nix build .#nixosConfigurations.<host>.config.home-manager.users.<user>.home.activationPackage --no-link
sudo nixos-rebuild switch --flake .#<host>   # or: nh os switch
```

Note: Nix flakes only see files tracked by git — `git add` new files before evaluating.

CI (`.github/workflows/ci.yml`): flake check, formatting check, devshell build, and full flake
evaluation.
