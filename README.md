# vansh

The AGNOS voice shell: hear, decide, speak. Written in [Cyrius](https://github.com/MacCracken/cyrius).

This version is the whole loop without a microphone. When it starts, vansh trains a small network to tell four sounds
apart. Then it makes one of each, listens to it, and answers out loud in words.

```text
$ vansh
Playing on HDMI 1 (card 0, device 7, monitor XB323U).
Learning four sounds... 3.5 s, and named 200 of 200 new ones.
  made rising     heard rising     100.0% sure   says "That sound was rising."
  made falling    heard falling    100.0% sure   says "That sound was falling."
  made two-tones  heard two-tones  100.0% sure   says "That was two tones."
  made hum        heard hum        100.0% sure   says "That was a steady hum."
Every reply matched its sound.
```

It understands no words yet: it recognises those four generated sounds and nothing else. A live microphone is the next
step ([roadmap](docs/development/roadmap.md)).

## Build and run

```sh
cyrius deps                              # fetch the libraries
cyrius build src/main.cyr build/vansh
./build/vansh                            # aloud
./build/vansh --mute --wav talk.wav      # no speaker; the conversation goes to a file
```

| Option | |
|---|---|
| `--sound NAME` | `rising`, `falling`, `two-tones`, `hum`, or `all` (the default) |
| `--mute` | do not use a speaker |
| `--wav FILE` | also write the conversation, 48 kHz 16-bit stereo |
| `--outputs` | list the sound outputs, and what is known of each |
| `--card N`, `--device N` | the output to play on, instead of the one vansh chooses |
| `--seed N` | the start of the random numbers; the same seed makes the same sounds |

The exit status is the loop's own check: 0 when every reply matched the sound that was made, 1 when one did not or
something failed, 2 for a command line it does not understand.

vansh plays straight to the sound card, and says which output it chose: one with a monitor that takes sound (HDMI or
DisplayPort) if there is one awake, otherwise the first that is not muted. On Linux nothing else can be playing there at the
time, and `/dev/snd` belongs to the desktop session and the `audio` group: another login is refused.

## How it works

| Step | File | Built on |
|---|---|---|
| Make a sound | `src/sound.cyr` | [tyche](https://github.com/MacCracken/tyche)'s random stream |
| Turn it into a 16 x 16 picture of pitch over time | `src/features.cyr` | [hisab](https://github.com/MacCracken/hisab)'s FFT |
| Name it | `src/ear.cyr` | [rosnet](https://github.com/MacCracken/rosnet)'s layers, on [attn11](https://github.com/MacCracken/attn11)'s hearing recipe |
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
