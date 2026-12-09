set -u

S=$(pwd)
B=$TEST_BUILD
rval=0
umask 022
MALLOC_OPTIONS=S
ASAN_OPTIONS=detect_leaks=0
AWK=awk
export MALLOC_OPTIONS ASAN_OPTIONS AWK

run() {
	"$@" || rval=$((rval + 1))
}

cd "$B/lib/util" || exit 1
for t in digest_test mktemp_test getgrouplist_test \
	hexchar_test hltq_test json_test multiarch_test open_parent_dir_test \
	parse_gids_test progname_test regex_test strsplit_test strtobool_test \
	strtoid_test strtomode_test strtonum_test uuid_test; do
	run "./$t"
done
ln -sf progname_test progname_test2
run ./progname_test2
run sh regress/harness sudo_conf
run sh regress/harness sudo_parseln

cd "$B/lib/eventlog" || exit 1
E=$S/lib/eventlog/regress
run ./check_parse_json "$E"/parse_json/*.in
run ./store_json_test "$E"/eventlog_store/*.json.in
run ./store_sudo_test "$E"/eventlog_store/*.json.in
mkdir -p regress/logwrap
./check_wrap "$E/logwrap/check_wrap.in" >regress/logwrap/check_wrap.out
run diff regress/logwrap/check_wrap.out "$E/logwrap/check_wrap.out.ok"

cd "$B/lib/iolog" || exit 1
I=$S/lib/iolog/regress
run ./check_iolog_path "$I/iolog_path/data"
run ./check_iolog_mkpath

cd "$B/plugins/sudoers" || exit 1
P=$S/plugins/sudoers/regress
mkdir -p regress/parser
run ./check_addr "$P/parser/check_addr.in"
run ./check_base64
./check_digest >regress/parser/check_digest.out
run diff regress/parser/check_digest.out "$P/parser/check_digest.out.ok"
run ./check_editor
run ./check_env_pattern "$P/env_match/data"
run ./check_exptilde
run ./check_fill
run ./check_gentime
run ./check_serialize_list
run ./check_starttime
run ./check_unesc
for g in sudoers testsudoers visudo; do
	run sh regress/harness "$g"
done

cd "$B/src" || exit 1
run ./check_net_ifs
run ./check_ttyname

cd "$B/fuzz" || exit 1
run ./fuzz_sudo_conf "$S"/lib/util/regress/corpus/seed/sudo_conf/*
run ./fuzz_sudoers "$S"/plugins/sudoers/regress/sudoers/*.in
run ./fuzz_policy "$S"/plugins/sudoers/regress/corpus/seed/policy/*

[ "$rval" -eq 0 ]
