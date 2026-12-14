#!/bin/sh
# Start Vicinae once KeePassXC's default Secret Service collection is unlocked.
vicinae ping >/dev/null 2>&1 && exit 0
until busctl --user get-property org.freedesktop.secrets /org/freedesktop/secrets/aliases/default org.freedesktop.Secret.Collection Locked 2>/dev/null | grep -q 'b false'; do sleep 2; done
exec vicinae server
