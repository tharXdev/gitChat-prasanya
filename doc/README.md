# Project 2: Git-Chat, reloaded

**Author:** [Prasanya]  
**Date:** 2025-12-02
**Version:** 0.0.5  

## Abstract
This report documents the implementation of "Git-Chat, reloaded", a bash-based chat application using Git as a backend. The project aims to enhance the previous iteration by adding a management script, configuration handling, and meta-commands for statistics and file sharing.

## Introduction
The goal of this project is to deepen the understanding of Git, Bash scripting, and Linux tools. Building upon a basic Git-based chat, this iteration introduces a robust management script (`init.sh`) to handle the chat lifecycle and a feature-rich client (`git-chat.sh`) that supports user interaction, statistics, and file sharing. Key challenges included managing the Git state programmatically and parsing user input for meta-commands.

## Methods
The project was implemented using Bash scripting on a Linux-like environment.

### 1. Management Script (`init.sh`)
The `init.sh` script is designed to reset the chat environment to a pristine state. It performs the following actions:
- Removes the existing backend directory (`.chat_backend`).
- Re-initializes a new Git repository.
- Creates an initial empty commit to ensure a valid `HEAD`.

### 2. Chat Application (`git-chat.sh`)
The core logic was redesigned to be modular:
- **Configuration**: A `config` function sets environment variables for constants like `CHAT_DIR`, colors, and history length.
- **Message Handling**: Messages are appended to `chat.log`, staged, and committed to the Git repository.
- **Meta-Commands**:
    - `/stats`: Parses the git log to calculate message counts per user and displays a histogram.
    - `/share`: Copies a specified file to the backend and commits it, making it available to other users.
    - `/afk`: Creates a status file to indicate the user is away.
    - `/leaderboard`: A custom command that lists the top 5 most active users.
- **UI**: ANSI escape codes are used to colorize output (e.g., errors in red, info in blue).

## Results
The implementation successfully meets the defined goals.

- **Goal 1**: The Git repository is initialized and ready for remote linking.
- **Goal 2**:
    - `init.sh` correctly resets the environment.
    - `git-chat.sh` supports all required meta-commands.
    - The `/stats` command visualizes user activity.
    - The `/share` command allows file distribution.
    - The UI is enhanced with colors for better readability.

## Discussion
The use of Git as a backend for a chat application is unconventional but demonstrates the flexibility of version control systems. The `init.sh` script simplifies testing by providing a quick way to reset the state. The modular structure of `git-chat.sh` allows for easy extension, as demonstrated by the addition of the `/leaderboard` command. Future improvements could include real-time updates without polling and conflict resolution for simultaneous messages.

## Conclusion
"Git-Chat, reloaded" successfully demonstrates advanced Bash scripting and Git automation. The tools created provide a functional and extensible chat environment. 
