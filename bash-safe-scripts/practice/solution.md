# Solution — lesson 28 practice

**Part 1: stop instead of doing damage.** `set -euo pipefail` at the top stops the script at the first failing command,
so a failed `cd` no longer carries on in the wrong folder. But `cd ""` does NOT fail (it stays where you are), and
`set -u` only catches variables that are not set at all, not empty ones. `SRC=${1:?...}` stops the script with a message
when the argument is missing OR empty, so `"$SRC/tmp/"*` can never become `/tmp/*`.

**Part 2: names with spaces.** Quote every variable (`"$SRC"`, `"$DEST"`, `"$f"`), and loop over the glob `*.log`
instead of `$(ls *.log)`, which splits names on spaces. Keep the star outside the quotes: `"$SRC"/tmp/*`.

The fixed script:

```bash
#!/bin/bash
set -euo pipefail
# archive.sh SRC DEST — moves every .log file from SRC into DEST, then empties SRC/tmp
SRC=${1:?usage: archive.sh SRC DEST}
DEST=${2:?usage: archive.sh SRC DEST}
mkdir -p "$DEST"
cd "$SRC"
for f in *.log; do
  mv "$f" "$DEST/"
done
rm -rf "${SRC:?}"/tmp/*
echo "archived to $DEST"
```

You can type it in nano (`nano /work/archive.sh`), or make the same changes with sed, one part per line:

```sh
cd /work && sed -i -e '1a set -euo pipefail' -e 's/^SRC=\$1$/SRC=${1:?usage: archive.sh SRC DEST}/' -e 's/^DEST=\$2$/DEST=${2:?usage: archive.sh SRC DEST}/' archive.sh
cd /work && sed -i -e 's/^mkdir -p \$DEST$/mkdir -p "$DEST"/' -e 's/^cd \$SRC$/cd "$SRC"/' -e 's/\$(ls \*\.log)/*.log/' -e 's|mv \$f \$DEST/|mv "$f" "$DEST/"|' -e 's|rm -rf \$SRC/tmp/\*|rm -rf "${SRC:?}"/tmp/*|' archive.sh
```

Then run `sh /practice/check.sh`: all checks should say PASS. `shellcheck archive.sh` should have little left to say.
