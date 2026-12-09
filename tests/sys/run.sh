#!/bin/sh
[ "$(id -u)" -eq 0 ] || exec sudo sh "$0" "$@"
cd "$(dirname "$0")/../.." || exit 1

R=$1
PAM=/etc/pam.d/tundra-sudo-test

for dep in setpriv script install; do
	command -v "$dep" >/dev/null || {
		echo "missing dependency: $dep" >&2
		exit 1
	}
done
case $(findmnt -no OPTIONS -T /var/tmp) in
*nosuid*)
	echo "/var/tmp is mounted nosuid: setuid tests cannot run" >&2
	exit 1
	;;
esac

cleanup() {
	rm -rf "$R"
	rm -f "$PAM"
}
trap cleanup EXIT INT TERM

rm -rf "$R"
install -d -m 755 "$R"
install -m 4755 build/sys/sudo "$R/sudo"
install -m 755 build/sys/visudo "$R/visudo"
printf '%s\n' '#!/bin/sh' '[ "$PAM_TYPE" = auth ] || exit 0' \
	'p=$(tr -d "\000")' '[ "$p" = tundra ]' >"$R/pass.sh"
printf '%s\n' '#!/bin/sh' 'printf "edited by %s\n" "$(id -u)" >>"$1"' >"$R/edit.sh"
chmod 755 "$R/pass.sh" "$R/edit.sh"
printf 'auth required pam_exec.so expose_authtok quiet %s/pass.sh\n' "$R" >"$PAM"
printf '%s\n' 'account required pam_permit.so' 'session required pam_permit.so' >>"$PAM"
printf '%s\n' 'Defaults use_pty' 'Defaults timestamp_type=tty' \
	'Defaults timestamp_timeout=60' 'Defaults pam_service=tundra-sudo-test' \
	'root ALL=(ALL:ALL) ALL' 'nobody ALL=(ALL:ALL) ALL' >"$R/sudoers"
chmod 440 "$R/sudoers"
: >"$R/sudo.conf"
chmod 644 "$R/sudo.conf"

rc=0
for t in tests/sys/t-*.sh; do
	printf '# %s\n' "$t"
	R=$R sh "$t" || rc=1
done
exit $rc
