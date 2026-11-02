#!/bin/sh
set -e

clear
S_TIME=$(date +%s)
CUR_DIR=$(cd $(dirname $0); pwd)
. $CUR_DIR/common.sh

start_banner

${CUR_DIR}/step01-register_kong_entities_using_deck.sh http://kong-gateway:8001
${CUR_DIR}/step01-register_kong_entities_using_deck.sh http://kong-gateway-hybrid-cp:9001

finish_banner $S_TIME
