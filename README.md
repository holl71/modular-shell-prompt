# modular-shell-prompt

A modular Bash prompt with git branch and exit-code segments. The PROMPT_COMMAND hook lives in prompt.sh and reads settings from prompt.toml.

```bash
source ./prompt.sh
```

Copy prompt.toml to ~/.config/shell-prompt/prompt.toml, then source prompt.sh from .bashrc.
