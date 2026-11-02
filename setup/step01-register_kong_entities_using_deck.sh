#!/bin/sh
set -e

CUR_DIR=$(cd $(dirname $0); pwd)
. $CUR_DIR/common.sh
. $CUR_DIR/custom.sh

call_show_start_banner

SET_DIR=$(call_path_of_setup $CUR_DIR)
echo "### the dir for setting up  = [$SET_DIR] ##########"

DECK_KONG_ADDR=http://kong-gateway:8001
DECK_NETWORK_OPT="--network intra-net"
if [ $# -gt 0 ]; then
	DECK_KONG_ADDR=$1
fi
echo "### the deck kong addr = [$DECK_KONG_ADDR] ##########"

# setup配下の全decK state file(*.yaml)を対象にする(services/routes/pluginsなど今後の追加にも自動対応)
DECK_FILES=""
for PATHFILE in $(find $SET_DIR -name '*.yaml' | sort); do
	DECK_FILES="$DECK_FILES $(realpath --relative-to=$SET_DIR $PATHFILE)"
done
echo "### the deck target files = [$DECK_FILES] ##########"

echo "\n### 🚀 deck gateway ping ##########"
call_run_deck $DECK_KONG_ADDR "$DECK_NETWORK_OPT" $SET_DIR gateway ping

echo "\n### 🔍 deck gateway validate ##########"
call_run_deck $DECK_KONG_ADDR "$DECK_NETWORK_OPT" $SET_DIR gateway validate $DECK_FILES

echo "\n### 📦 deck gateway sync ##########"
call_run_deck $DECK_KONG_ADDR "$DECK_NETWORK_OPT" $SET_DIR gateway sync $DECK_FILES

call_show_finish_banner
