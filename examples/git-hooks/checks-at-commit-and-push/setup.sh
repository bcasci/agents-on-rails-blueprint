# git does not install hooks when a repo is cloned. Each copy of the repo must point git at the
# hooks folder once. Run this line from every place a copy of the repo is set up.

# 1. In bin/setup, which people run after cloning (Rails generates this file):
#      system! "git config core.hooksPath .githooks"
#
# 2. In the agent's coding tool, when a session starts, so every agent session has the hooks even
#    in a fresh copy. For Claude Code, in .claude/settings.json:
#      "hooks": {
#        "SessionStart": [
#          { "hooks": [ { "type": "command",
#                         "command": "git -C \"$CLAUDE_PROJECT_DIR\" config core.hooksPath .githooks" } ] }
#        ]
#      }
#
# 3. In the setup script of any cloud environment where agents run.

git config core.hooksPath .githooks
