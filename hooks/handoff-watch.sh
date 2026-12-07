#!/bin/sh
# Used by `/handoff watch`: print "NEW_TASK <file>" once for each task that
# appears in the inbox after the watch starts. Runs under /bin/sh on purpose,
# so an empty inbox is not an error even when the user's shell is zsh.
INBOX="__HANDOFF_DIR__/inbox"
cd "$INBOX" || { echo "WATCH_ERROR inbox not found: $INBOX"; exit 1; }

seen=" "
for f in *.md; do [ -e "$f" ] && seen="$seen$f "; done

while true; do
  for f in *.md; do
    [ -e "$f" ] || continue
    case "$seen" in
      *" $f "*) ;;
      *) echo "NEW_TASK $f"; seen="$seen$f " ;;
    esac
  done
  sleep 2
done
