{
  environment.variables = {
    TERMINAL = "ghostty";

    GNUPGHOME = "\${XDG_DATA_HOME:-$HOME/.local/share}/gnupg";
    HISTFILE = "\${XDG_STATE_HOME:-$HOME/.local/state}/bash/history";
    INPUTRC = "\${XDG_CONFIG_HOME:-$HOME/.config}/readline/inputrc";
  };
}
