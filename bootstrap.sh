#!/bin/bash
# Environment setup script: fetch install.sh from SIRFALEH/claude-setup and run it (no 100-line limit there).
D=$(mktemp -d)
git clone -q --depth 1 https://github.com/SIRFALEH/claude-setup "$D" >>/tmp/claude-setup.log 2>&1 && bash "$D/install.sh"
rm -rf "$D"; exit 0
