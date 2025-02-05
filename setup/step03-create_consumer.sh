#!/bin/sh

CUR_DIR=$(cd $(dirname $0); pwd)
. $CUR_DIR/functions.sh

call_show_start_banner

SET_DIR=$(call_path_of_setup $CUR_DIR)
echo "### the dir for setting up  = [$SET_DIR] ##########"

HOST_NM=localhost:8001
if [ $# -gt 0 ]; then
	HOST_NM=$1
fi
echo "### the host to request is [$HOST_NM] ##########"

RESOURCE=consumers
call_curl_post_ptrn_files $SET_DIR $HOST_NM $RESOURCE

call_show_finish_banner
