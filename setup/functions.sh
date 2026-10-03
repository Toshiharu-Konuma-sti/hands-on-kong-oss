
# {{{ call_own_fname()
call_own_fname()
{
	OFNM=$(basename $0)
	echo "$OFNM"
}
# }}}

# {{{ call_path_of_setup()
# $1: the current directory
call_path_of_setup()
{
	TARGET=$(realpath $1/../setup)
	echo "$TARGET"
}
# }}}

# {{{ call_curl_post_ptrn_files()
# $1: a directory path of setup
# $2: a host to post
# $3: a url path of API
call_curl_post_ptrn_files()
{
	PATH_PATTERN="$1/$3/*.json"
	for PATHFILE in $PATH_PATTERN; do
		API_URL=http://$2/$3
		echo "\n--------------------------------------------------"
		echo $PATHFILE
		curl -v -X POST \
			$API_URL \
			-H 'Content-Type: application/json' \
			-d @$PATHFILE
	done
}
# }}}

# {{{ call_curl_post_credential_files()
# $1: file path (file matching pattern with "*")
# $2: a host to post
# $3: a url path of API
# $4: user name to assign a credential
call_curl_post_credential_files()
{
	PATH_PATTERN=$1
	for PATHFILE in $PATH_PATTERN; do
		PG_NAME=`echo $PATHFILE | sed -e 's/.*\/cd-//' -e 's/\.json$//'`
		API_URL=http://$2/$3/$4/$PG_NAME
		echo "\n--------------------------------------------------"
		echo $PATHFILE
		curl -v -X POST \
			$API_URL \
			-H 'Content-Type: application/json' \
			-d @$PATHFILE
	done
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


# {{{ call_show_start_banner()
# $0: the name of the script being executed 
call_show_start_banner()
{
	echo ">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>\n> START: Script = [$(call_own_fname)]\n>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>"
}
# }}}

# {{{ call_show_finish_banner()
# $0: the name of the script being executed 
call_show_finish_banner()
{
	echo "\n<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<\n< FINISH: Script = [$(call_own_fname)]\n<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<"
}
# }}}
