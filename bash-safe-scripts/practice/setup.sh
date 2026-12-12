#!/bin/sh
# setup.sh — writes the unsafe script /work/archive.sh (the thing to fix) and a small demo folder /work/demo.
# Meant to run inside the throwaway container from start.sh. Only touches /work.
set -e
W=${WORK:-/work}
mkdir -p "$W"
cd "$W"
rm -rf archive.sh demo
cat > archive.sh <<'EOF'
#!/bin/bash
# archive.sh SRC DEST — moves every .log file from SRC into DEST, then empties SRC/tmp
SRC=$1
DEST=$2
mkdir -p $DEST
cd $SRC
for f in $(ls *.log); do
  mv $f $DEST/
done
rm -rf $SRC/tmp/*
echo "archived to $DEST"
EOF
mkdir -p "demo/app logs/tmp"
touch "demo/app logs/web.log" "demo/app logs/old errors.log" "demo/app logs/notes.txt" "demo/app logs/tmp/cache.tmp"
echo
cat /practice/TASK.md 2>/dev/null || true
