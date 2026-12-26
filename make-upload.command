#!/bin/bash
# Mac version of make-upload.bat: makes the smaller copy of the splat to upload to Cloudflare, in the upload folder.
. "$(dirname "$0")/mac-common.sh"
find_node
get_splat nodownload
node make-upload.mjs || fail "Making the upload copy didn't work. Read the message above."
open upload
pause
