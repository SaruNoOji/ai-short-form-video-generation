#!/bin/sh
set -eu

FILES_DIR="${FILES_DIR:-/files}"
MAX_AGE_DAYS="${MAX_AGE_DAYS:-1}"

if [ "$FILES_DIR" != "/files" ]; then
  echo "Refusing cleanup outside /files" >&2
  exit 1
fi

find "$FILES_DIR" -maxdepth 1 -type f \
  \( -name 'n8n-audio-*.mp3' -o -name 'n8n-video-*.mp4' -o -name 'n8n-final-*.mp4' \) \
  -mtime "+$MAX_AGE_DAYS" -print -delete
