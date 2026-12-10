
# {{{ check_models_dir()
# docker compose に自動作成(root所有)させないよう、事前に models ディレクトリを検証する
# $1: the current directory
check_models_dir()
{
	_cur_dir=$1
	_models_dir=${_cur_dir}/models
	echo "\n### START: Check the models directory ##########"
	if [ ! -d "${_models_dir}" ]; then
		echo "[ERROR] Model directory not found: ${_models_dir}" >&2
		echo "Run ${_cur_dir}/BEFORE_CONTAINER_DOWNLOAD_MODELS.sh first." >&2
		exit 1
	fi
	if [ ! -w "${_models_dir}" ] || [ ! -x "${_models_dir}" ]; then
		echo "[ERROR] Model directory is not writable or accessible: ${_models_dir}" >&2
		echo "Check its ownership and permissions with: ls -ld \"${_models_dir}\"" >&2
		exit 1
	fi
}
# }}}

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

# {{{ call_run_deck()
# deckをローカルにインストールせず、公式コンテナイメージ(kong/deck)で実行する
# $1: deckの --kong-addr 相当のURL (例: http://kong-gateway:8001)
# $2: dockerの --network オプション(コンテナ名解決が不要な場合は空文字)
# $3: /files としてマウントするディレクトリ
# $4以降: deckのサブコマンドと引数 (例: gateway ping)
call_run_deck()
{
	DECK_ADDR=$1
	DECK_NET_OPT=$2
	MOUNT_DIR=$3
	shift 3

	docker run --rm \
		$DECK_NET_OPT \
		-v $MOUNT_DIR:/files \
		-w /files \
		-e DECK_KONG_ADDR=$DECK_ADDR \
		kong/deck:latest "$@"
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
