#!/bin/bash
# git-chat.sh - Git-based Chat Application

# --- Configuration ---
function config() {
    # Constants and Settings
    export CHAT_DIR=".chat_backend"
    export USERNAME_FILE=".username"
    export HISTORY_LENGTH=20
    export REFRESH_RATE=2
    
    # Colors
    export RED='\033[0;31m'
    export GREEN='\033[0;32m'
    export BLUE='\033[0;34m'
    export YELLOW='\033[0;33m'
    export NC='\033[0m' # No Color
}

# Load configuration
config

# --- Helper Functions ---
function print_error() {
    echo -e "${RED}[ERROR] $1${NC}"
}

function print_info() {
    echo -e "${BLUE}[INFO] $1${NC}"
}

function check_backend() {
    if [ ! -d "$CHAT_DIR" ] || [ ! -d "$CHAT_DIR/.git" ]; then
        print_error "Chat backend not initialized. Run './init.sh reset' first."
        exit 1
    fi
}

function get_username() {
    if [ -f "$USERNAME_FILE" ]; then
        cat "$USERNAME_FILE"
    else
        read -p "Enter your username: " user
        echo "$user" > "$USERNAME_FILE"
        echo "$user"
    fi
}

function handle_stats() {
    echo -e "${BLUE}--- Message Statistics ---${NC}"
    cd "$CHAT_DIR" || return
    
    # Count messages per user (based on commit author)
    git log --pretty=format:'%an' | sort | uniq -c | sort -nr | while read count user; do
        # Simple bar chart
        bar=$(printf '%*s' "$count" | tr ' ' '#')
        echo -e "${YELLOW}$user${NC}: $bar ($count)"
    done
    cd ..
}

function handle_share() {
    local file_path="$1"
    if [ -z "$file_path" ]; then
        print_error "Usage: /share <file_path>"
        return
    fi

    if [ ! -f "$file_path" ]; then
        print_error "File not found: $file_path"
        return
    fi

    local filename=$(basename "$file_path")
    local dest="$CHAT_DIR/shared_$filename"
    
    cp "$file_path" "$dest"
    cd "$CHAT_DIR" || return
    git add "shared_$filename"
    git commit -m "Shared file: $filename" --quiet
    cd ..
    
    echo -e "${BLUE}Shared file: $filename${NC}"
}

function handle_afk() {
    local msg="${1:-Away from keyboard}"
    local user=$(get_username)
    
    cd "$CHAT_DIR" || return
    echo "[AFK] $user: $msg" > "afk_$user.txt"
    git add "afk_$user.txt"
    git commit -m "AFK: $user" --quiet
    cd ..
    
    echo -e "${GREEN}Status set to AFK: $msg${NC}"
}

function handle_leaderboard() {
    echo -e "${BLUE}--- Leaderboard (Most Active Users) ---${NC}"
    cd "$CHAT_DIR" || return
    git log --pretty=format:'%an' | sort | uniq -c | sort -nr | head -n 5 | awk '{print $2 " (" $1 " messages)"}'
    cd ..
}

function process_input() {
    local input="$1"
    local user=$(get_username)

    if [[ "$input" == /* ]]; then
        # Meta-command
        local cmd=$(echo "$input" | awk '{print $1}')
        local args=$(echo "$input" | cut -d' ' -f2-)

        case "$cmd" in
            "/stats")
                handle_stats
                ;;
            "/share")
                handle_share "$args"
                ;;
            "/afk")
                handle_afk "$args"
                ;;
            "/leaderboard")
                handle_leaderboard
                ;;
            "/quit"|"/exit")
                echo "Bye!"
                exit 0
                ;;
            *)
                print_error "Unknown command: $cmd"
                ;;
        esac
    else
        # Normal message
        cd "$CHAT_DIR" || return
        local timestamp=$(date +"%Y-%m-%d %H:%M:%S")
        echo "[$timestamp] $user: $input" >> chat.log
        git add chat.log
        git commit -m "Message from $user" --quiet
        cd ..
    fi
}

function display_chat() {
    clear
    echo -e "${BLUE}--- Git-Chat (User: $(get_username)) ---${NC}"
    echo "Commands: /stats, /share <file>, /afk <msg>, /leaderboard, /quit"
    echo "---------------------------------------------------"
    
    if [ -f "$CHAT_DIR/chat.log" ]; then
        tail -n "$HISTORY_LENGTH" "$CHAT_DIR/chat.log"
    fi
    
    # Show shared files
    echo "---------------------------------------------------"
    echo -e "${YELLOW}Shared Files:${NC}"
    ls "$CHAT_DIR" | grep "shared_" | sed 's/shared_//'
}

# --- Main Loop ---

check_backend

# Initial display
display_chat

# Background loop to refresh chat
(
    while true; do
        sleep "$REFRESH_RATE"
        cd "$CHAT_DIR" || exit
        git pull --quiet > /dev/null 2>&1
        cd ..
        # We can't easily update the display in the background without messing up input
        # So we'll rely on the user pressing enter or a manual refresh for now,
        # or we could use a more complex cursor handling.
        # For simplicity in this bash script, we might just pull.
    done
) &
BG_PID=$!

trap "kill $BG_PID; exit" SIGINT SIGTERM

while true; do
    display_chat
    read -p "> " input
    process_input "$input"
done
