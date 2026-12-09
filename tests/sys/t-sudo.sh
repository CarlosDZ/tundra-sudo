S=$R/sudo
fail=0

check() {
	if [ "$1" = "$2" ]; then
		echo "ok - $3"
	else
		printf 'not ok - %s\n# got:\n%s\n# want:\n%s\n' "$3" "$1" "$2"
		fail=1
	fi
}

pty() {
	setpriv --reuid=65534 --regid=65534 --clear-groups \
		env -i PATH=/usr/bin:/bin HOME=/ SHELL=/bin/sh \
		script -qec "$1" /dev/null | tr -d '\r'
}

check "$(pty "printf 'tundra\n' | $S -S id -u 2>/dev/null")" "0" \
	"the right password runs the command as root"
check "$(pty "printf 'bad\nbad\nbad\n' | $S -S id -u 2>/dev/null; echo \$?")" \
	"1" "a wrong password is refused"
check "$(pty "printf 'tundra\n' | $S -S true 2>/dev/null; $S -n id -u")" "0" \
	"within the hour the same terminal needs no password"
check "$(pty "$S -n true 2>/dev/null; echo \$?")" "1" \
	"another terminal asks again"
check "$(pty "printf 'tundra\n' | $S -S true 2>/dev/null; $S -k
	$S -n true 2>/dev/null; echo \$?")" "1" "sudo -k forgets it"

printf 'line\n' >"$R/target"
chmod 644 "$R/target"
pty "printf 'tundra\n' | SUDO_EDITOR=$R/edit.sh $S -S -e $R/target 2>/dev/null" \
	>/dev/null
check "$(cat "$R/target")" "line
edited by 65534" "sudoedit runs the editor as the user and writes as root"
check "$(stat -c '%U %a' "$R/target")" "root 644" \
	"and the file keeps its owner and mode"

gone=
for o in "-R /" "--chroot=/" "-r x" "--role=x" "-t x" "--type=x" "--host=x" \
	"-hx"; do
	out=$($S $o id 2>&1)
	case $out in
	*"invalid option"* | *"unrecognized option"*) ;;
	*) gone="$gone [$o]" ;;
	esac
done
check "$gone" "" "-R, -r, -t and the remote host are invalid options"
check "$($S -h x id 2>&1 | grep -c 'uid=')" "0" "-h is only the help"

sed "s|^@includedir .*|@includedir $R/d|" data/sudoers >"$R/tundra"
mkdir -p "$R/d"
chmod 440 "$R/tundra"
check "$("$R/visudo" -c -q -f "$R/tundra" >/dev/null 2>&1; echo $?)" "0" \
	"visudo accepts the sudoers of Tundra"
printf 'Defaults noexec\nroot ALL = ALL\n' >"$R/bad1"
printf 'root ALL = NOEXEC: /bin/ls\n' >"$R/bad2"
printf 'root ALL =\n' >"$R/bad3"
chmod 440 "$R/bad1" "$R/bad2" "$R/bad3"
for f in bad1 bad2 bad3; do
	check "$("$R/visudo" -c -q -f "$R/$f" >/dev/null 2>&1; echo $?)" "1" \
		"visudo refuses $f"
done

exit $fail
