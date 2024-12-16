
# {{{ call_path_of_setup()
# $1: the current directory
call_path_of_setup()
{
	TARGET=$(realpath $1/../setup)
	echo "$TARGET"
}
# }}}

# {{{ call_curl_post_ptrn_files()
# $1: file path (file matching pattern with "*")
# $2: a path of API
call_curl_post_ptrn_files()
{
	PATH_PATTERN=$1
	for PATHFILE in $PATH_PATTERN; do
		API_URL=http://localhost:8001/$2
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
# $2: a path of API
# $3: user name to assign a credential
call_curl_post_credential_files()
{
	PATH_PATTERN=$1
	for PATHFILE in $PATH_PATTERN; do
		PG_NAME=`echo $PATHFILE | sed -e 's/.*\/cd-//' -e 's/\.json$//'`
		API_URL=http://localhost:8001/$2/$3/$PG_NAME
		echo "\n--------------------------------------------------"
		echo $PATHFILE
		curl -v -X POST \
			$API_URL \
			-H 'Content-Type: application/json' \
			-d @$PATHFILE
	done
}
# }}}

