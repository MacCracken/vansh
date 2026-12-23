#!/bin/sh
# cli.sh — a built vansh from the outside: its options, output, WAV file and exit status.
#
#   sh tests/cli.sh build/vansh
#
# Nothing here plays a sound: every run that gets as far as a speaker is --mute, or asks for card 31, which no machine
# this runs on has. And no run here has an option that listens to a microphone, not even one that must be refused: if
# the refusal broke, the test would listen. tests/cli.tcyr has those, with pretend cards.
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
for flag in listen hear sound mute wav card device outputs inputs unmute meter boost seed help version; do
    says out "--$flag"
done

# A command line it does not understand is refused before anything is learned or opened.
for args in "--loud" "extra" "--sound whistle" "--card 32" "--card -2" "--device 32" "--device -2" "--seed x" "--wav" \
    "--card 31 --wav --mute" "--hear" "--hear --mute" "--hear x.wav --sound hum" "--hear x.wav --wav x.wav" \
    "--outputs --card 1" "--outputs --wav x.wav"; do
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

# A recording it cannot use is refused before anything is learned.
run 1 --mute --hear "$dir/none.wav"
says err 'cannot listen to .*none\.wav: it cannot be read, or is over 256 MB$'
silent out
echo "This is a letter, not a sound, and more than long enough to be one." > "$dir/letter.wav"
run 1 --mute --hear "$dir/letter.wav"
says err 'cannot listen to .*letter\.wav: it is not a WAV file, or is cut short$'
silent out

# Learning takes seconds, so these three, which are looked at last, learn while the others do.
"$vansh" --mute --sound hum --seed 2 --wav "$dir/two.wav" > "$dir/two.out" 2>&1 &
two=$!
"$vansh" --mute --sound hum --seed 1 --wav "$dir/again.wav" > "$dir/again.out" 2>&1 &
again=$!
"$vansh" --mute --sound falling --wav "$dir/no-such-folder/x.wav" > "$dir/lost.out" 2> "$dir/lost.err" &
lost=$!

# The conversation: four sounds, each heard as itself and answered with its own sentence.
run 0 --mute --wav "$dir/all.wav"
silent err
says out 'was right about [12][0-9][0-9] of 200 new ones\.$'
says out '^  made rising  *heard rising  *[0-9.]*% sure   says "That sound was rising\."$'
says out '^  made falling  *heard falling  *[0-9.]*% sure   says "That sound was falling\."$'
says out '^  made two-tones  *heard two-tones  *[0-9.]*% sure   says "That was two tones\."$'
says out '^  made hum  *heard hum  *[0-9.]*% sure   says "That was a steady hum\."$'
says out '^Every reply matched its sound\.$'
size=$(wc -c < "$dir/all.wav")
[ "$size" -gt 1000000 ] || bad "a WAV file of $size bytes"

# That conversation, played back to it: it hears its own four sounds in it.
run 0 --mute --hear "$dir/all.wav" --wav "$dir/heard.wav"
silent err
for sound in rising falling two-tones hum; do
    says out "^  at  *[0-9.]* s:  0\.6 s  heard $sound  *[0-9.]*% sure "
done
[ "$(grep -c '^  at 0\.0 s:' "$dir/out")" = 1 ] || bad "not one sound at the start"
says out "^Answered $(grep -c '% sure' "$dir/out") sounds\.\$"
[ -s "$dir/heard.wav" ] || bad "it wrote no WAV file"

# One sound, and the seed: the same one makes the same file, another does not.
run 0 --mute --sound hum --wav "$dir/hum.wav"
wait "$two" || bad "--seed 2 failed"
wait "$again" || bad "--seed 1 failed"
[ "$(grep -c '^  made ' "$dir/out")" = 1 ] || bad "not one sound"
says out '^  made hum '
cmp -s "$dir/hum.wav" "$dir/again.wav" || bad "seed 1, the default, made another file"
if cmp -s "$dir/hum.wav" "$dir/two.wav"; then bad "seed 2 made the same file"; fi

got=0
wait "$lost" || got=$?
now="vansh --mute --sound falling --wav no-such-folder/x.wav"
[ "$got" = 1 ] || bad "exit status $got, not 1"
says lost.out '^  made falling '
says lost.err 'cannot write .*no-such-folder/x\.wav: error 2$'

[ "$failed" = 0 ] || { echo "$failed checks failed"; exit 1; }
echo "The command line does what the README says."
