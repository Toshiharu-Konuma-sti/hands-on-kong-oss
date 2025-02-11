#!/bin/sh

clear
S_TIME=$(date +%s)
CUR_DIR=$(cd $(dirname $0); pwd)

echo "############################################################"
echo "# START SCRIPT"
echo "############################################################"

echo "\n### START: Destory existing containers ##########"
docker-compose \
	-f docker-compose.yml \
	-f docker-compose-hybrid.yml \
	down \
	--remove-orphans

echo "\n### START: Generate a certificate/key pair ##########"
mkdir -p $CUR_DIR/gateway-hybrid/cluster
rm -f $CUR_DIR/gateway-hybrid/cluster/*
docker run --rm \
	--name kong-generate-keypair \
	-v $CUR_DIR/gateway-hybrid/cluster:/usr/local/kong/cluster \
	kong:3.7.1 \
	/bin/sh -c "cd /usr/local/kong/cluster && kong hybrid gen_cert"

echo "\n### START: Create new containers ##########"
docker-compose \
	-f docker-compose.yml \
	-f docker-compose-hybrid.yml \
	up -d \
	--remove-orphans

echo "\n### START: Show a list of container ##########"
docker ps -a

cat << EOS

/************************************************************
 * Information:
 * - Access to Kong Manager OSS with the URL below.
 *   - http://localhost:8002/
 ***********************************************************/

EOS

E_TIME=$(date +%s)
DURATION=$((E_TIME - S_TIME))

echo "############################################################"
echo "# FINISH SCRIPT ($DURATION seconds)"
echo "############################################################"
