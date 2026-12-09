set -u

B=$1
TIME=$2
S=$(pwd)
rval=0
export ASAN_OPTIONS=detect_leaks=0 LC_ALL=C

fuzz() {
	name=$1
	dict=$2
	shift 2
	corpus=$B/corpus/$name
	mkdir -p "$corpus" "$B/artifacts"
	cp "$@" "$corpus"/
	echo "fuzz_$name: $TIME s"
	unshare -rn "$B/fuzz_$name" -dict="$dict" -max_len=4096 \
		-max_total_time="$TIME" \
		-artifact_prefix="$B/artifacts/$name-" -print_final_stats=1 \
		"$corpus" >"$B/fuzz_$name.log" 2>&1 || {
		echo "fuzz_$name: failed, see $B/fuzz_$name.log and $B/artifacts"
		rval=1
	}
	grep -E '^stat::number_of_executed_units|^stat::peak_rss_mb' \
		"$B/fuzz_$name.log"
}

U=$S/lib/util/regress
P=$S/plugins/sudoers/regress
fuzz sudo_conf "$U/fuzz/fuzz_sudo_conf.dict" "$U"/corpus/seed/sudo_conf/*
fuzz sudoers "$P/fuzz/fuzz_sudoers.dict" "$P"/sudoers/*.in
fuzz policy "$P/fuzz/fuzz_policy.dict" "$P"/corpus/seed/policy/*

exit $rval
