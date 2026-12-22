# Working on vansh

The [README](../../README.md) covers building, running and what each file does.

## Test

```sh
cyrius test tests/ear.tcyr               # sounds, features, network, training
cyrius test tests/voice.tcyr             # replies, speech, tape, WAV, a missing sound card
cyrius test tests/loop.tcyr              # whole turns, and an ear that is wrong
cyrius test tests/speaker.tcyr           # choosing a card and playing, on pretend cards
cyrius test                              # all four
sh tests/cli.sh build/vansh              # the built program from the outside; it plays nothing
```

`speaker.tcyr` replaces vani's functions with its own, so its build warns of duplicates.

`--bounds` checks array bounds as they run, and `cyrius build --aarch64` builds for the other processor.

## Add a sound

1. `src/sound.cyr`: a number in `VanshSound` before `VANSH_SOUND_COUNT`, a name, and how to make it. The network grows
   to match.
2. `src/reply.cyr`: its sentence.
3. `src/cli.cyr`: its name in the `--sound` choices, in the same order as the numbers.
4. Tests: the sound's pitch and level (`ear.tcyr`), how the sentence is pronounced (`voice.tcyr`), and the sentence
   itself (`loop.tcyr`, `cli.sh`).
5. Try many seeds. The exam at startup needs 190 of 200, and a harder set of sounds may need more than
   `VANSH_LESSON_STEPS`.
