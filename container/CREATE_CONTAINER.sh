#!/bin/sh

S_TIME=$(date +%s)
CUR_DIR=$(cd $(dirname $0); pwd)
. $CUR_DIR/common.sh


# {{{ destory_container()
destory_container()
{
	_cur_dir=$1
	echo "\n### START: Destory existing containers ##########"
	docker compose \
		-f ${_cur_dir}/docker-compose.yml \
		-f ${_cur_dir}/docker-compose-hybrid.yml \
		-f ${_cur_dir}/docker-compose-ollama.yml \
		down \
		--volumes \
		--remove-orphans
}
# }}}

# {{{ create_container()
create_container()
{
	_cur_dir=$1
	echo "\n### START: Create new containers ##########"
	docker compose \
		-f ${_cur_dir}/docker-compose.yml \
		-f ${_cur_dir}/docker-compose-hybrid.yml \
		-f ${_cur_dir}/docker-compose-ollama.yml \
		up -d \
		--remove-orphans
}
# }}}

# {{{ generate_certificate()
generate_certificate()
{
	_cur_dir=$1
	echo "\n### START: Generate a certificate/key pair ##########"
	mkdir -p ${_cur_dir}/gateway-hybrid/cluster
	# Kongコンテナは kong ユーザ(uid 1001)で動くため、ホスト側ディレクトリに書き込めない。
	# rootで生成し、CP/DPが読めるよう所有者を kong に変更する(既存ファイルの削除もコンテナ内で行う)
	docker run --rm \
		--name kong-generate-keypair \
		--user root \
		-v ${_cur_dir}/gateway-hybrid/cluster:/usr/local/kong/cluster \
		kong:3.9.4 \
		/bin/sh -c "cd /usr/local/kong/cluster && rm -f cluster.crt cluster.key && kong hybrid gen_cert && chown kong:kong cluster.crt cluster.key"
}
# }}}

# {{{ show_url()
show_url()
{
	cat << EOS

/************************************************************
 * Information:
 * - Access to each tools with the URL below.
 *   - Kong Manager OSS: http://localhost:8002  for Traditional mode
 *   - Kong Manager OSS: http://localhost:9002  for Hybrid mode
 *   - Redis Commander:  http://localhost:18081
 *   - Ollama:           http://localhost:11434
 ***********************************************************/

EOS
}
# }}}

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
		destory_container $CUR_DIR
		generate_certificate $CUR_DIR
		create_container $CUR_DIR
		show_list_container
		show_url
		finish_banner $S_TIME
		time docker logs -f ollama-init
		;;
	*)
		show_usage
		exit 1
		;;


esac
