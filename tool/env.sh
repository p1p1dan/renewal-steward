# Source this file before building:  . /workspace/renewal-steward/tool/env.sh
# or, on this machine:               . /home/box/sdk/env.sh
if [ -f /home/box/sdk/env.sh ]; then
  . /home/box/sdk/env.sh
fi
export PUB_CACHE="${PUB_CACHE:-/home/box/sdk/pub-cache}"
