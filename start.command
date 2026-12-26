#!/bin/bash
# Mac version of start.bat: opens the site the way visitors see it. Double-click it in Finder; close this window to stop the site.
. "$(dirname "$0")/mac-common.sh"
find_node
get_splat
free_port
open_site ""
node serve.mjs
