#!/bin/sh
# far <words…>: a command on the server ($server, set before). Read in by the kits' deploy/send.sh.
# An unknown or changed server is refused, and nobody is asked for a password: the key lies in the owner's ssh-agent.
# On Windows that agent belongs to Windows; the ssh of Git Bash would never find it.
far() {
  ssh=ssh; windows=$(cygpath "${SYSTEMROOT:-C:/Windows}" 2> /dev/null)/System32/OpenSSH/ssh.exe
  if [ "$(command -v ssh)" = /usr/bin/ssh ] && [ -x "$windows" ]; then ssh=$windows; fi
  MSYS2_ARG_CONV_EXCL='*' "$ssh" -o BatchMode=yes -o StrictHostKeyChecking=yes -o ConnectTimeout=15 -o ServerAliveInterval=15 "$server" "$@"
}
