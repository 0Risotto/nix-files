# modules/home/apps/claude-code.nix — Claude Code pointed at DeepSeek's Anthropic API
{ pkgs, ... }:
let
  # Claude Code runs this on demand instead of storing a key in its settings.
  # The key itself lives at ~/.config/claude/deepseek.key (mode 600, outside
  # the Nix store and outside git), so it never leaks into the world-readable
  # store or a published generation.
  apiKeyHelper = pkgs.writeShellScript "claude-deepseek-key" ''
    set -eu
    key_file="''${XDG_CONFIG_HOME:-$HOME/.config}/claude/deepseek.key"
    if [ ! -r "$key_file" ]; then
      echo "claude: missing $key_file — run claude-set-deepseek-key" >&2
      exit 1
    fi
    cat "$key_file"
  '';

  # Prompts without echoing, writes with umask 077, and keeps the key out of
  # shell history (it is read from stdin, never passed as an argument).
  setKey = pkgs.writeShellApplication {
    name = "claude-set-deepseek-key";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      key_file="''${XDG_CONFIG_HOME:-$HOME/.config}/claude/deepseek.key"
      mkdir -p "$(dirname "$key_file")"

      printf 'DeepSeek API key (input hidden): ' >&2
      IFS= read -rs key
      printf '\n' >&2

      case "$key" in
        sk-*) ;;
        *)
          echo "error: that does not look like a DeepSeek API key (sk-…)" >&2
          exit 1
          ;;
      esac

      umask 077
      printf '%s\n' "$key" > "$key_file"
      chmod 600 "$key_file"
      echo "wrote $key_file (mode 600)"
    '';
  };
in
{
  home.packages = [
    pkgs.claude-code
    setKey
  ];

  # Claude Code reads user settings from ~/.claude/settings.json; the env block
  # is documented by DeepSeek's Claude Code integration guide. `force` replaces
  # a file left behind by a previous manual `claude` run.
  home.file.".claude/settings.json" = {
    force = true;
    text = builtins.toJSON {
      theme = "dark";

      # Printed on demand from the 600-mode key file above.
      apiKeyHelper = toString apiKeyHelper;

      env = {
        ANTHROPIC_BASE_URL = "https://api.deepseek.com/anthropic";
        ANTHROPIC_MODEL = "deepseek-flash[1m]";
        ANTHROPIC_DEFAULT_OPUS_MODEL = "deepseek-flash[1m]";
        ANTHROPIC_DEFAULT_SONNET_MODEL = "deepseek-flash[1m]";
        ANTHROPIC_DEFAULT_HAIKU_MODEL = "deepseek-flash";
        CLAUDE_CODE_SUBAGENT_MODEL = "deepseek-flash";
        CLAUDE_CODE_EFFORT_LEVEL = "max";
        CLAUDE_CODE_AUTO_COMPACT_WINDOW = "786432";

        # This is a third-party endpoint: do not phone home to Anthropic.
        CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
      };
    };
  };
}
