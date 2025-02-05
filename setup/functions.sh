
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
