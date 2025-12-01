#!/bin/bash

# init.sh - Management script for Git-Chat

CHAT_DIR=".chat_backend"

function log_info() {
    echo -e "\033[34m[INFO]\033[0m $1"
}

function log_success() {
    echo -e "\033[32m[SUCCESS]\033[0m $1"
}

function reset_chat() {
    log_info "Resetting Git-Chat..."

    if [ -d "$CHAT_DIR" ]; then
        rm -rf "$CHAT_DIR"
        log_info "Removed existing backend directory."
    fi

    mkdir -p "$CHAT_DIR"
    cd "$CHAT_DIR" || exit 1
    git init --quiet
    
    # Create an initial empty commit so we have a HEAD
    touch .gitkeep
    git add .gitkeep
    git commit -m "Initial commit" --quiet

    cd ..
    log_success "Git-Chat reset to pristine state."
}

# Check if arguments are provided
if [ "$1" == "reset" ]; then
    reset_chat
else
    echo "Usage: $0 reset"
    exit 1
fi
