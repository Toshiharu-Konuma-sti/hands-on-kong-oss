#!/bin/sh

S_TIME=$(date +%s)
CUR_DIR=$(cd $(dirname $0); pwd)
. $CUR_DIR/common.sh
. $CUR_DIR/custom.sh

case "$1" in
	"down")
		start_banner
		check_required_commands "docker"
		destory_container $CUR_DIR
		show_list_container
		finish_banner $S_TIME
		;;
	"list")
		clear
		show_list_container
		;;
	"info")
		show_url
		;;
	"")
		clear
		start_banner
		check_required_commands "docker"
		check_models_dir $CUR_DIR
		destory_container $CUR_DIR
		generate_certificate $CUR_DIR
		create_container $CUR_DIR
		show_list_container
		show_url
		time docker logs -f ollama-init
		finish_banner $S_TIME
		;;
	*)
		show_usage
		exit 1
		;;
esac
