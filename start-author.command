#!/bin/bash
# Mac version of start-author.bat: opens the author tools. Double-click it in Finder; close this window to stop the site.
. "$(dirname "$0")/mac-common.sh"
find_node
get_splat
free_port
open_site "?author"
node serve.mjs
pause "The server stopped. Read the message above, then press any key to close this window."
