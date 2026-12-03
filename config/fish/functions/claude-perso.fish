function claude-perso --wraps claude --description 'Claude Code con la cuenta personal'
    CLAUDE_CONFIG_DIR=$HOME/.config/claude-perso command claude $argv
end
