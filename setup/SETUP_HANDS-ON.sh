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

$CUR_DIR/step01-create_service.sh
$CUR_DIR/step02-create_route.sh
$CUR_DIR/step03-create_consumer.sh
$CUR_DIR/step04-create_plugin.sh
$CUR_DIR/step05-grant_credential.sh

HOST_HYB=localhost:9001
$CUR_DIR/step01-create_service.sh $HOST_HYB
$CUR_DIR/step02-create_route.sh $HOST_HYB
$CUR_DIR/step03-create_consumer.sh $HOST_HYB

E_TIME=$(date +%s)
DURATION=$((E_TIME - S_TIME))

echo "\n############################################################"
echo "# FINISH SCRIPT ($DURATION seconds)"
echo "############################################################"
