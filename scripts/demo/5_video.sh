#!/bin/bash
V=$(ls -t ~/Videos/Screencasts/* 2>/dev/null | head -1)
echo "Playing backup recording: $V"
xdg-open "$V" >/dev/null 2>&1 &
