#!/bin/sh
set -e

CUR_DIR=$(cd $(dirname $0); pwd)
. $CUR_DIR/common.sh
. $CUR_DIR/functions.sh

call_show_start_banner

SET_DIR=$(call_path_of_setup $CUR_DIR)
echo "### the dir for setting up  = [$SET_DIR] ##########"

HOST_NM=localhost:8001
if [ $# -gt 0 ]; then
	HOST_NM=$1
fi
echo "### the host to request is [$HOST_NM] ##########"

# デフォルトはKongコンテナ(kong-gateway)と同一のDockerネットワークに参加して直接到達する。
# host.docker.internal 経由だと、admin APIがホストの 127.0.0.1 にのみbindされているため届かない。
DECK_NETWORK_OPT="--network intra-net"
DECK_KONG_ADDR=http://kong-gateway:8001
if [ $# -gt 0 ]; then
	# ホストが明示指定された場合はネットワーク参加せずそのアドレスへ直接アクセスする
	DECK_NETWORK_OPT=""
	DECK_KONG_ADDR=http://$HOST_NM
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
