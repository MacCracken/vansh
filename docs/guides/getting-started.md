# Working on vansh

The [README](../../README.md) covers building, running and what each file does.

## Test

```sh
cyrius test tests/ear.tcyr               # practice sounds, picture, convolutions, network, training
cyrius test tests/inputs.tcyr            # sound inputs, their levels and switches, on pretend cards
cyrius test tests/gate.tcyr              # noticing a sound, recordings, WAV files
cyrius test tests/live.tcyr              # a conversation in a pretend room
cyrius test tests/cli.tcyr               # which microphone it takes, and options that clash
cyrius test tests/voice.tcyr             # replies, speech, tape, WAV, a missing sound card
cyrius test tests/loop.tcyr              # whole turns, and an ear that is wrong
cyrius test tests/speaker.tcyr           # choosing a card and playing, on pretend cards
cyrius test                              # all of them
sh tests/cli.sh build/vansh              # the built program from the outside; it plays and records nothing
```

`speaker.tcyr`, `inputs.tcyr`, `live.tcyr` and `cli.tcyr` replace vani's functions with their own, so their builds warn
of duplicates.

A test must not open a real microphone, whatever goes wrong in it. So `cli.sh` has no option that could, not even one
that should be refused; `cli.tcyr` tries those, with pretend cards.

`--bounds` checks array bounds as they run, and `cyrius build --aarch64` builds for the other processor.

## Judge the ear

`--hear FILE --mute` prints what vansh makes of a recording. Use sounds and voices the practice sounds were not made
from, and try several `--seed`s: a lesson can come out 2 % better or worse, and one seed proves little.

## Add a sound

1. `src/sound.cyr`: a number in `VanshSound` before `VANSH_SOUND_COUNT`, and a name. The network grows to match.
2. `src/practice.cyr`: its notes in `_vansh_compose`, and a clear example in `vansh_sound_example`. Take it out of the
   sounds without a reply, if it was one.
3. `src/ear.cyr`: how often it comes up in a lesson, in `_vansh_ear_example`.
4. `src/reply.cyr`: its sentence.
5. `src/cli.cyr`: its name in the `--sound` choices, in the same order as the numbers.
6. Tests: the sound (`ear.tcyr`), how the sentence is pronounced (`voice.tcyr`), and the sentence itself (`loop.tcyr`,
   `cli.sh`).
7. Judge it, as above. The exam at startup needs 140 of 200.
