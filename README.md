# vansh

The AGNOS voice shell: hear, decide, speak. Written in [Cyrius](https://github.com/MacCracken/cyrius).

When it starts, vansh trains a small network to tell four sounds from everything else: a rising tone, a falling tone, a
low note then a high one, and a hum. Then it listens to a microphone and answers those four out loud, in words. Without
one, it makes the sounds itself.

```text
$ vansh
Playing on HDMI 1 (card 0, device 7, monitor XB323U).
Learning four sounds... 7.5 s, and was right about 169 of 200 new ones.
  made rising     heard rising     87.9% sure   says "That sound was rising."
  made falling    heard falling    85.5% sure   says "That sound was falling."
  made two-tones  heard two-tones  65.2% sure   says "That was two tones."
  made hum        heard hum        57.9% sure   says "That was a steady hum."
Every reply matched its sound.
```

It understands no words yet ([roadmap](docs/development/roadmap.md)). Speech, knocks and other tunes are "something
else", which it does not answer. The 200 new ones are a hard exam: many are drowned in hiss, and a fifth are none of
the four.

## Build and run

```sh
cyrius deps                              # fetch the libraries
cyrius build src/main.cyr build/vansh
./build/vansh                            # aloud
./build/vansh --mute --wav talk.wav      # no speaker; the conversation goes to a file
./build/vansh --listen                   # answer what the microphone hears, until Ctrl-C
```

| Option | |
|---|---|
| `--listen` | listen to the loudest sound input and answer, until Ctrl-C |
| `--hear FILE` | the same with a 48 kHz WAV file in place of a microphone |
| `--sound NAME` | `rising`, `falling`, `two-tones`, `hum`, or `all` (the default) |
| `--mute` | do not use a speaker |
| `--wav FILE` | also write the conversation, 48 kHz 16-bit stereo |
| `--outputs` | list the sound outputs, and what is known of each |
| `--card N`, `--device N` | the output to play on, instead of the one vansh chooses |
| `--inputs` | listen to each sound input for a moment and say how loud it is; `--unmute` turns recording on |
| `--meter` | show how loud the loudest input is for ten seconds; `--boost` turns the microphone boost up |
| `--seed N` | the start of the random numbers; the same seed makes the same sounds |

The exit status is the loop's own check: 0 when every reply matched the sound that was made, 1 when one did not or
something failed, 2 for a command line it does not understand. With `--hear` it is 0 once the file has been heard.

vansh plays straight to the sound card, and says which output it chose: one with a monitor that takes sound (HDMI or
DisplayPort) if there is one awake, otherwise the first that is not muted. On Linux nothing else can be playing there at the
time, and `/dev/snd` belongs to the desktop session and the `audio` group: another login is refused.

## With a microphone

Keep quiet for the first second after the lesson, while it learns what the room sounds like. Then whistle or hum, and
pause: vansh answers when the sound is over. It does not listen while it speaks. If it hears nothing, `--meter` shows
whether your voice moves the level at all, and `--meter --boost` turns the microphone's own amplifier up and leaves it
up. A USB microphone can be unplugged while vansh listens: put it back into the same socket, and it goes on. `--listen`
keeps no sound: a sound is in memory until it is answered, and `--wav` is refused.

## How it works

| Step | File | Built on |
|---|---|---|
| Record | `src/inputs.cyr`, `src/down.cyr` | [vani](https://github.com/MacCracken/vani) |
| Notice a sound that stands out from the room, at any pitch | `src/gate.cyr`, `src/listen.cyr` | the same FFT as the picture |
| Turn it into a picture, 12 steps of time by 24 of pitch, less the room's hiss | `src/features.cyr` | [hisab](https://github.com/MacCracken/hisab)'s FFT |
| Name it, or none of these | `src/ear.cyr`, `src/conv.cyr` | [rosnet](https://github.com/MacCracken/rosnet), on [attn11](https://github.com/MacCracken/attn11)'s hearing recipe |
| Make sounds to practise on | `src/practice.cyr` | [tyche](https://github.com/MacCracken/tyche)'s random stream |
| Choose a reply | `src/reply.cyr` | a table |
| Speak it | `src/voice.cyr` | [shabda](https://github.com/MacCracken/shabda) (text to phonemes) and [svara](https://github.com/MacCracken/svara) (phonemes to sound) |
| Play it | `src/tape.cyr`, `src/outputs.cyr`, `src/speaker.cyr` | [vani](https://github.com/MacCracken/vani), [yukti](https://github.com/MacCracken/yukti) |

`src/turn.cyr` joins them. It is given the samples and never the name of the sound, so a right answer has to come from
listening.

## Test

```sh
cyrius test                              # tests/*.tcyr
sh tests/cli.sh build/vansh              # the program itself: options, output, WAV file, exit statuses
cyrius fuzz tests/hostile.fcyr           # clips full of NaN, infinities and noise
cyrius bench tests/vansh.bcyr            # docs/benchmarks.md has the numbers
```

## License

GPL-3.0-only

vansh holds shabdakosh's English word list, which comes from the
[CMU Pronouncing Dictionary](https://github.com/cmusphinx/cmudict), Copyright (C) 1993-2015
Carnegie Mellon University. Its licence asks a program's documentation to carry the notice: it is in
[LICENSE-CMUDICT](LICENSE-CMUDICT), and has to stay with every copy of the program.
