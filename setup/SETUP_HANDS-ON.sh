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

PATH_SV=services
PATH_RT=routes
PATH_PG=plugins
PATH_CN=consumers

PTN_CD=$SET_DIR/credentials/*.json
URI_CD=$PATH_CN
USERNM=taro.sios

call_curl_post_ptrn_files $SET_DIR $PATH_SV
call_curl_post_ptrn_files $SET_DIR $PATH_RT
call_curl_post_ptrn_files $SET_DIR $PATH_PG
call_curl_post_ptrn_files $SET_DIR $PATH_CN
call_curl_post_credential_files "$PTN_CD" $URI_CD $USERNM

E_TIME=$(date +%s)
DURATION=$((E_TIME - S_TIME))

echo "\n############################################################"
echo "# FINISH SCRIPT ($DURATION seconds)"
echo "############################################################"
