# units/home/shell/tmux.nix — tmux, replacing herdr.
#
# Keybinds mirror herdr's defaults (1-based tabs, h/j/k/l pane focus,
# v/- splits, x close, z zoom) so the muscle memory carries over: workspace is a
# session, tab a window, pane a pane.
#
# Theme: tokyonight-night, matching LazyVim (lua/plugins/transparency.lua keeps
# nvim transparent, this keeps the capsules on those accents). Status bar at the
# bottom, bar itself transparent so kitty's 0.85 opacity and niri's blur show
# through between the capsules.
#
# The powerline cap glyphs are built with `chr` from JSON escapes instead of
# being pasted: the U+E0B4/U+E0B6 characters are invisible in most editors and
# got stripped out of an earlier version of this file.
{ pkgs, ... }:
let
  chr = code: builtins.fromJSON "\"\\u${code}\"";
  leftCap = chr "E0B6";
  rightCap = chr "E0B4";

  # tokyonight-night
  bg = "#1a1b26";
  bgHighlight = "#292e42";
  fgDark = "#a9b1d6";
  blue = "#7aa2f7";
  purple = "#bb9af7";
  green = "#9ece6a";
in
{
  programs.tmux = {
    enable = true;

    # herdr used C-;, but that key never arrives from kitty here (the extended
    # key handshake does not land), so it would silently do nothing. C-a is
    # delivered by every terminal; pressing it twice sends a literal C-a.
    prefix = "C-a";
    baseIndex = 1;
    terminal = "tmux-256color";
    shell = "${pkgs.fish}/bin/fish";
    keyMode = "vi";
    focusEvents = true;
    mouse = true;
    escapeTime = 0;
    historyLimit = 1000000;
    sensibleOnTop = false;

    extraConfig = ''
      unbind C-b
      set -g detach-on-destroy off
      set -g renumber-windows on
      set -g set-clipboard on
      set -g allow-passthrough on
      set -ga terminal-overrides ',*:RGB'

      # Keep extended keys on: it costs nothing and makes ctrl+; deliverable on
      # terminals that do complete the handshake (see the secondary prefix).
      set -s extended-keys on
      set -as terminal-features 'xterm*:extkeys'

      # ── theme: tokyonight-night, capsules on a transparent bar ──
      set -g status-position bottom
      set -g status-style "bg=default,fg=${fgDark}"
      set -g status-left-length 40
      set -g status-right-length 80
      set -g status-left "#[fg=${bg},bg=${blue},bold] #{session_name} #[fg=${blue},bg=default]${leftCap}"
      set -g status-right "#[fg=${green},bg=default]${rightCap}#[fg=${bg},bg=${green}] #{b:pane_current_path} #[fg=${green},bg=default]${rightCap}#[fg=${purple}] %H:%M "
      set -g window-status-separator ""
      set -g window-status-format "#[fg=${bgHighlight},bg=default]${leftCap}#[fg=${fgDark},bg=${bgHighlight}] #{window_index}:#{window_name} #[fg=${bgHighlight},bg=default]${rightCap}"
      set -g window-status-current-format "#[fg=${blue},bg=default]${leftCap}#[fg=${bg},bg=${blue},bold] #{window_index}:#{window_name} #[fg=${blue},bg=default]${rightCap}"
      set -g pane-border-style "fg=${bgHighlight}"
      set -g pane-active-border-style "fg=${blue}"

      # ── keybinds (herdr parity) ──
      # Secondary prefix: if a terminal ever delivers ctrl+;, use it too.
      bind -n C-\; switch-client -T prefix
      bind ? list-keys
      bind s show-options -g
      bind q detach-client
      bind R source-file ~/.config/tmux/tmux.conf \; display "reloaded"
      bind o show-messages
      bind w choose-tree -Zs
      bind g command-prompt -p "session:" "switch-client -t '%%'"
      bind N new-session
      bind W command-prompt -I "#S" "rename-session '%%'"
      bind D kill-session
      bind c new-window
      bind T command-prompt -I "#W" "rename-window '%%'"
      bind p previous-window
      bind n next-window
      bind 1 select-window -t 1
      bind 2 select-window -t 2
      bind 3 select-window -t 3
      bind 4 select-window -t 4
      bind 5 select-window -t 5
      bind 6 select-window -t 6
      bind 7 select-window -t 7
      bind 8 select-window -t 8
      bind 9 select-window -t 9
      bind X kill-window
      bind P command-prompt -I "#T" "select-pane -T '%%'"
      bind e capture-pane -S - \; save-buffer /tmp/tmux-scrollback.txt \; new-window "nvim /tmp/tmux-scrollback.txt"
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R
      bind Tab select-pane -t :.+
      bind BTab select-pane -t :.-
      bind v split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind x kill-pane
      bind z resize-pane -Z
      bind b set -g status
      bind r display-menu -T "Resize" -x C -y C "Left" h "resize-pane -L 5" "Down" j "resize-pane -D 5" "Up" k "resize-pane -U 5" "Right" l "resize-pane -R 5"
    '';
  };
}
