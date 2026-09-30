#!/bin/bash
# Workspace startup layout — sourced from autostart.conf via symlink to dotfiles

DOOLA="$HOME/projects/doola"

wait_for_class() {
    local class="$1"
    local timeout="${2:-20}"
    local elapsed=0
    while [ $elapsed -lt $timeout ]; do
        if hyprctl clients -j 2>/dev/null | jq -e --arg c "$class" \
            '[.[] | select(.class | test($c; "i"))] | length > 0' >/dev/null 2>&1; then
            return 0
        fi
        sleep 0.5
        elapsed=$((elapsed + 1))
    done
    return 1
}

# Wait for Hyprland to be fully ready
sleep 3

# Workspace 1: Chrome left (60%) + Firefox right (40%)
# Note: ## escapes # in Hyprland; using bash -c avoids that issue entirely
hyprctl dispatch exec "[workspace 1 silent] bash -c 'google-chrome-stable --pinned-tab-count=2 \"https://doola.awsapps.com/start/#/?tab=accounts\" \"https://grafana.doola.com/d/PTSqcpJWk/backend-overview?orgId=1&from=now-12h&to=now&timezone=browser&var-service=auth&var-environment=production\" \"https://doolahq.atlassian.net/jira/software/projects/PENG/boards/2/backlog?jql=assignee%20%3D%206409ac6d0e0ddcdce1903b69\" \"https://github.com/doolahq/doola-data/pulls\"'"
hyprctl dispatch exec "[workspace 1 silent] firefox"

# Workspace 2: nvim left (60%) + claude right (40%)
hyprctl dispatch exec "[workspace 2 silent] alacritty --class alacritty-nvim --working-directory $DOOLA -e nvim ."
hyprctl dispatch exec "[workspace 2 silent] alacritty --class alacritty-claude --working-directory $DOOLA -e claude"

# Set 60/40 split on workspace 1 — focus Chrome (left) and widen it
wait_for_class "Google-chrome" 20 && {
    hyprctl dispatch workspace 1
    sleep 0.5
    hyprctl dispatch focuswindow class:Google-chrome
    hyprctl dispatch splitratio +0.1
}

# Set 60/40 split on workspace 2 — focus nvim terminal (left) and widen it
wait_for_class "alacritty-nvim" 20 && {
    hyprctl dispatch workspace 2
    sleep 0.5
    hyprctl dispatch focuswindow class:alacritty-nvim
    hyprctl dispatch splitratio +0.1
}

# Scratchpad (SUPER+S): Slack left (60%) + Notion right (40%)
hyprctl dispatch exec "[workspace special:scratchpad silent] slack"
hyprctl dispatch exec "[workspace special:scratchpad silent] notion-app"

# Set 60/40 split on scratchpad — toggle it open, set ratio, hide again
wait_for_class "slack" 20 && {
    hyprctl dispatch togglespecialworkspace scratchpad
    sleep 0.5
    hyprctl dispatch focuswindow class:Slack
    hyprctl dispatch splitratio +0.1
    hyprctl dispatch togglespecialworkspace scratchpad
}

# Land on workspace 1
hyprctl dispatch workspace 1
