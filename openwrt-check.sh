#!/bin/sh

# MIT License
#
# Copyright (c) 2025 Daniel Andersson
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

set -e

QUIET=0
VERBOSE=0

while getopts "vq" opt; do
  case $opt in
    v)
      VERBOSE=1
      ;;
    q)
      QUIET=1
      ;;
    \?)
      echo "Invalid option: -$OPTARG" >&2
      exit 1
      ;;
  esac
done

CURRENT_VERSION=`/bin/ubus call system board | /usr/bin/jsonfilter -e '$.release.version'`
[ "$VERBOSE" -eq 1 ] && [ $QUIET -eq 0 ] && echo "Found version:   $CURRENT_VERSION"

/usr/bin/wget -q 'https://downloads.openwrt.org/.versions.json' -O /tmp/versions.json || exit 1

STABLE_VERSION=`/usr/bin/jsonfilter -i /tmp/versions.json -e '@.stable_version'`
[ "$VERBOSE" -eq 1 ] && [ "$QUIET" -eq 0 ] && echo "Found latest:    $STABLE_VERSION"

TARGET=`/bin/ubus call system board | /usr/bin/jsonfilter -e '$.release.target'`
[ "$VERBOSE" -eq 1 ] && [ "$QUIET" -eq 0 ] && echo "TARGET: $TARGET"

PROFILES_URL="https://downloads.openwrt.org/releases/$STABLE_VERSION/targets/$TARGET/profiles.json"
/usr/bin/wget -q "$PROFILES_URL" -O /tmp/profiles.json || exit 1

CURRENT_REVISION=`/bin/ubus call system board | /usr/bin/jsonfilter -e '$.release.revision'`
[ "$VERBOSE" -eq 1 ] && [ "$QUIET" -eq 0 ] && echo "Found revision:  $CURRENT_REVISION"

STABLE_REVISION=`/usr/bin/jsonfilter -i /tmp/profiles.json -e '$.version_code'`
[ "$VERBOSE" -eq 1 ] && [ "$QUIET" -eq 0 ] && echo "Stable revision: $STABLE_REVISION"

if [ "$CURRENT_REVISION" == "$STABLE_REVISION" ]; then
        if [ "$QUIET" -ne 1 ]; then
                echo "Already at latest version: $STABLE_VERSION-$STABLE_REVISION"
        fi

        /bin/rm /tmp/versions.json /tmp/profiles.json
        exit 0
fi

echo "Found a new version: $STABLE_VERSION-$STABLE_REVISION"

BOARD=`/bin/ubus call system board | /usr/bin/jsonfilter -e '$.board_name'`
[ "$VERBOSE" -eq 1 ] && [ "$QUIET" -eq 0 ] && echo "BOARD:  $BOARD"

/usr/bin/jsonfilter -i /tmp/profiles.json -e '$.profiles.*' | /bin/grep -i "\"$BOARD\"" > /tmp/profile.json
/usr/bin/jsonfilter -i /tmp/profile.json -e '$.images.*' | /bin/grep -i '"type": "sysupgrade"' > /tmp/image.json
NAME=`/usr/bin/jsonfilter -i /tmp/image.json -e '$.name'`

/bin/rm /tmp/versions.json /tmp/profiles.json /tmp/profile.json /tmp/image.json

DOWNLOAD_URL="https://downloads.openwrt.org/releases/$STABLE_VERSION/targets/$TARGET/$NAME"
/usr/bin/wget -q "$DOWNLOAD_URL" -O "/tmp/$NAME" || exit 1

SHAHASH_URL="https://downloads.openwrt.org/releases/$STABLE_VERSION/targets/$TARGET/sha256sums"
/usr/bin/wget -q "$SHAHASH_URL" -O "/tmp/sha256sums" || exit 1

(cd /tmp && /usr/bin/sha256sum -c /tmp/sha256sums) 2> /dev/null | /bin/grep -e 'OK$'
