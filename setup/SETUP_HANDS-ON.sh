#!/bin/sh

clear
S_TIME=$(date +%s)
echo "############################################################"
echo "# START SCRIPT"
echo "############################################################"

CUR_DIR=$(cd $(dirname $0); pwd)
. $CUR_DIR/functions.sh

SET_DIR=$(call_path_of_setup $CUR_DIR)
echo "### the dir for setting up  = [$SET_DIR] ##########"

PTN_SV=$SET_DIR/service/sv-*.json
URI_SV=services
PTN_RT=$SET_DIR/route/rt-*.json
URI_RT=routes
PTN_PG=$SET_DIR/plugin/pg-*.json
URI_PG=plugins
PTN_CN=$SET_DIR/consumer/consumer.json
URI_CN=consumers
PTN_CD=$SET_DIR/consumer/cd-*.json
URI_CD=$URI_CN
USERNM=taro.sios

call_curl_post_ptrn_files "$PTN_SV" $URI_SV
call_curl_post_ptrn_files "$PTN_RT" $URI_RT
call_curl_post_ptrn_files "$PTN_PG" $URI_PG
call_curl_post_ptrn_files "$PTN_CN" $URI_CN
call_curl_post_credential_files "$PTN_CD" $URI_CD $USERNM

E_TIME=$(date +%s)
DURATION=$((E_TIME - S_TIME))

echo "\n############################################################"
echo "# FINISH SCRIPT ($DURATION seconds)"
echo "############################################################"
