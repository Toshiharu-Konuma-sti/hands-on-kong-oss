#!/bin/sh

CUR_DIR=$(cd $(dirname $0); pwd)
. $CUR_DIR/functions.sh

call_show_start_banner

SET_DIR=$(call_path_of_setup $CUR_DIR)
echo "### the dir for setting up  = [$SET_DIR] ##########"

PTN_CD=$SET_DIR/credentials/*.json
URI_CD=consumers
USERNM=taro.sios
call_curl_post_credential_files "$PTN_CD" $URI_CD $USERNM

call_show_finish_banner
