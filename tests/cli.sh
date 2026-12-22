#!/bin/sh
# cli.sh — a built vansh from the outside: its options, output, WAV file and exit status.
#
#   sh tests/cli.sh build/vansh
#
# Nothing here plays a sound: every run that gets as far as a speaker is --mute, or asks for card 31, which no machine
# this runs on has.
set -u
vansh=${1:?usage: sh tests/cli.sh PROGRAM}
version=$(cat "$(dirname "$0")/../VERSION")
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
failed=0

# run STATUS ARGS...: run vansh, which must exit with STATUS. Its output goes to $dir/out and $dir/err.
run() {
    want=$1; shift
    got=0
    "$vansh" "$@" > "$dir/out" 2> "$dir/err" || got=$?
    now="vansh $*"
    [ "$got" = "$want" ] || bad "exit status $got, not $want"
}
bad() { echo "FAIL: $now: $1"; failed=$((failed + 1)); }
says() { grep -q -- "$2" "$dir/$1" || bad "no '$2' in what it printed"; }
silent() { [ ! -s "$dir/$1" ] || bad "it printed: $(head -1 "$dir/$1")"; }

run 0 --version
says out "^vansh $version\$"

run 0 --help
says out '^Usage: vansh \[options\]$'
for flag in sound mute wav card device outputs seed help version; do says out "--$flag"; done

# A command line it does not understand is refused before anything is learned or opened.
for args in "--loud" "extra" "--sound whistle" "--card 32" "--card -2" "--device 32" "--device -2" "--seed x" "--wav" \
    "--card 31 --wav --mute"; do
    # shellcheck disable=SC2086 # the words are separate arguments
    run 2 --mute $args
    says err '^vansh: '
    silent out
done
[ ! -e ./--mute ] || { bad "it wrote a file called --mute"; }

# Asked for an output there is not, it says so and learns nothing.
run 1 --card 31 --wav "$dir/none.wav"
says err 'cannot play: there is no such sound output'
silent out
run 1 --device 31
says err 'cannot play: there is no such sound output'

# The outputs of this machine, which may have none: one a line, as the options that choose it.
run 0 --outputs
silent err
if grep -v '^  --card [0-9]* --device [0-9]*  .' "$dir/out" | grep -qv '^This machine has no sound output\.$'; then
    bad "a line that is not an output"
fi

# The conversation: four sounds, each heard as itself and answered with its own sentence.
run 0 --mute --wav "$dir/all.wav"
silent err
says out 'named [12][0-9][0-9] of 200 new ones\.$'
says out '^  made rising  *heard rising  *[0-9.]*% sure   says "That sound was rising\."$'
says out '^  made falling  *heard falling  *[0-9.]*% sure   says "That sound was falling\."$'
says out '^  made two-tones  *heard two-tones  *[0-9.]*% sure   says "That was two tones\."$'
says out '^  made hum  *heard hum  *[0-9.]*% sure   says "That was a steady hum\."$'
says out '^Every reply matched its sound\.$'
size=$(wc -c < "$dir/all.wav")
[ "$size" -gt 1000000 ] || bad "a WAV file of $size bytes"

# One sound, and the seed: the same one makes the same file, another does not.
"$vansh" --mute --sound hum --seed 2 --wav "$dir/two.wav" > "$dir/two.out" 2>&1 &
two=$!
"$vansh" --mute --sound hum --seed 1 --wav "$dir/again.wav" > "$dir/again.out" 2>&1 &
again=$!
run 0 --mute --sound hum --wav "$dir/hum.wav"
wait "$two" || bad "--seed 2 failed"
wait "$again" || bad "--seed 1 failed"
[ "$(grep -c '^  made ' "$dir/out")" = 1 ] || bad "not one sound"
says out '^  made hum '
cmp -s "$dir/hum.wav" "$dir/again.wav" || bad "seed 1, the default, made another file"
if cmp -s "$dir/hum.wav" "$dir/two.wav"; then bad "seed 2 made the same file"; fi

run 1 --mute --sound falling --wav "$dir/no-such-folder/x.wav"
says out '^  made falling '
says err 'cannot write .*no-such-folder/x\.wav: error 2$'

[ "$failed" = 0 ] || { echo "$failed checks failed"; exit 1; }
echo "The command line does what the README says."
