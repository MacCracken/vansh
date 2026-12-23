# vansh — Roadmap

> What comes next, in order. What is true now is in [`state.md`](state.md), what shipped is in
> [`CHANGELOG.md`](../../CHANGELOG.md), and why it works as it does is in [`docs/adr/`](../adr/). The design is
> agnosticos's `docs/development/planning/talk-loop.md`.

**Build and test:** `cyrius deps`, `cyrius build src/main.cyr build/vansh`, `cyrius test`,
`sh tests/cli.sh build/vansh`, `cyrius fuzz tests/hostile.fcyr`. CI also runs the suites with `--bounds` and on aarch64.
The rules a change must meet are in `CLAUDE.md`.

**Who may open a microphone.** Only the maintainer, at the machine. No test, no script and no agent runs `--inputs`,
`--meter` or `--listen`: all three record. Tests use pretend cards (`tests/inputs.tcyr`, `tests/live.tcyr`), `--hear`
with a WAV file made by a program, or the sounds vansh makes itself. An agent that runs the loop adds `--mute`, so that
nothing is played.

Numbers marked 2026-12-22 come from scratch copies on a busy machine that day. Their ratios can be trusted, their times
are rough.

## Start here

### 1. USB microphones

A USB microphone is a sound card of its own. Four things in vansh do not fit one yet:

- **Formats and rates.** `vansh_mic_open` (`src/inputs.cyr`) tries 48 kHz with 32 or 16 bits, and nothing else. The
  kernel offers a USB microphone exactly as the device describes itself. Many have one fixed rate, and samples of three
  bytes become the format `S24_3LE`, which vani cannot set. A microphone that offers 48 kHz with 16 bits should work
  with today's code.
- **Names of the mute switch and the gain.** `vansh_input_mixer` asks for "Capture Switch" and "Capture Volume". A USB
  card puts its own name for the part first: "Mic Capture Switch". So vansh reports neither for such a card, and
  `--unmute` cannot turn it on.
- **Unplugging.** `_vansh_converse` (`src/cli.cyr`) ends the program when the microphone goes away.
- **Choosing.** No option names a microphone. `_vansh_loudest` takes the loudest input that is not muted, so a noisier
  input can win.

**The first session with the microphone.** Build vansh first (above), and run it from a desktop session at the machine:
another login may not open the sound devices. Do the steps in order and write down what each one printed. When one
fails, look it up in the table below: it says which piece of work that asks for.

1. Plug it in. Read `/proc/asound/cards`, then `/proc/asound/card*/stream0`. This records nothing, so an agent may do
   it. The part under "Capture:" lists every format, rate and channel count the device offers. Keep that text: the first
   tests are made from it.
2. The maintainer runs `build/vansh --inputs`. There should be one more line, with a level and a peak. "another program
   is using it" and "this login may not use it" mean what they say. Any other error in place of the level means that
   `vansh_mic_open` found nothing it could use.
3. If the level is very low, look for a mute button on the microphone. A missing "muted" or "gain" proves nothing here,
   because of the names above.
4. `build/vansh --meter`. Check that it says it listens to the USB microphone, then tap it and speak. If another input
   won, take that one's plug out and run it again. While it runs, `/proc/asound/card*/pcm*c/sub0/hw_params` shows the
   format and rate in use.
5. `build/vansh --listen`. It trains for about 8 s. Then stay quiet until it prints "Listening on" and the microphone's
   name. Whistle up, whistle down, and whistle a low note and then a high one, with a pause after each.
6. In the same run, hum a steady low note a few times. Is it noticed, and is it called a hum? This is the first hum
   through a microphone that may pass one on (see "Hums close to the hiss").
7. Pull the plug while it listens. Today vansh stops with an error: note the message. Put the plug back into the same
   port.
8. Write the result in `state.md`: the format and rate used, what was noticed, what was named, and what was not.

| What happened | What it asks for |
|---|---|
| Step 2 shows an error, and step 1 lists no 48 kHz | "Ask the card what it takes" and "Accept other rates" |
| Step 2 shows an error, and step 1 lists only `S24_3LE` | "Ask the card what it takes", and vani's part (see "Needs") |
| Step 3 or 4 shows silence, and there is no button | "Find the switch by the end of its name" |
| Step 4 listens to another input every time | An option that names the input, as `--card` does for the output |
| Step 4 shows the whistles, step 5 misses them or names them wrong | "A repeatable test of the ear", not USB work |
| Step 6: no hum is noticed | "Hums close to the hiss" |
| Step 7 ends the program | "Survive unplugging", whatever else happened |

If everything but step 7 works, the other three pieces are for the next microphone. "Survive unplugging" and then the
test of the ear come before them.

**The work.** Four pieces that can land one at a time. None needs the microphone until its last check.

1. **Ask the card what it takes.** Call `vani_format_negotiate` with 48 kHz, 32 bits, 2 channels in place of the fixed
   list, and open with what it answers. `vansh_mic_frame` must then ask vani for the bytes in a frame
   (`vani_bytes_per_frame`): channels times bits / 8 is right for three-byte samples and wrong for `S24_LE`, where 24
   bits sit in four bytes. `vansh_mic_sample` reads 16 and 32 bits only, and needs both 24-bit forms. vani can also
   answer with 8 bits: refuse that.
2. **Accept other rates.** `src/down.cyr` is built for 48 kHz. Bring 96, 32 and 16 kHz down to 8 kHz with whole steps,
   and 44.1 kHz with a fractional step through the same filter table. Refuse any other rate, and name it in the message.
   These become functions of the rate: the step (`vansh_down_take` uses `VANSH_RESAMPLE`, which must stay 6 for
   `src/tape.cyr` and `src/practice.cyr`), the number of filter taps (4 ms now), the 100 Hz high-pass factor in
   `_vansh_high_pass`, `VANSH_PIECE` and `VANSH_LISTEN_ROOM` (`src/listen.cyr`), `VANSH_LEVEL_SKIP` and
   `VANSH_LEVEL_FRAMES` (`src/inputs.cyr`), and the period and buffer that `vansh_mic_open` asks for.
3. **Find the switch by the end of its name.** Look through the card's own list of controls for a name that ends in
   "Capture Switch" or "Capture Volume", and set that one.
4. **Survive unplugging.** On `VANI_ERR_DISCONNECTED`, close the device, say so, and look once a second for an input
   with the same `yukti_audio_hw_id`. (For a microphone without a serial number that name holds the port, so it has to
   go back into the same one.) When it is back, open it and learn the room afresh. The kernel answers "no such device"
   on the old handle for good, so it has to be a new one. yukti also has a listener for plug events (`UdevMonitor`), but
   looking once a second is enough here.

**First step in the code:** "Accept other rates", because it needs no hardware and no other project. Give
`vansh_down_new` the rate, and test tones at 16, 32, 44.1, 48 and 96 kHz in `tests/gate.tcyr`, beside `test_down`:
within 0.5 dB from 500 Hz to 3.2 kHz, and tones above 4.2 kHz at least 50 dB down. (Today, at 48 kHz, the high-pass
takes 0.3 dB at 500 Hz and 1.9 dB at 200 Hz, and the low-pass 0.3 dB at 3.2 kHz, 1.9 dB at 3.4 kHz and 55 dB at
4.2 kHz.) If the session shows a different fault, start with the piece it asks for.

**Done when** the suites pass on pretend cards for each rate, format and name; a pretend card that goes away and comes
back is listened to again; and the maintainer has held one exchange through the real microphone. Until that run USB
microphones stay under "Not verified" in `state.md`.

**Needs from vani:** three-byte samples, and setting a listed control by its number. Both are on vani's roadmap. vani
reaches vansh only as part of the Cyrius standard library: `cyrius.cyml` cannot pin its own (a `[deps.vani]` tag beside
the bundled copy is ignored). So both arrive with a cyrius release that bundles the new vani, and the pin here has to
move to it. The rest does not wait. Rates, the frame size, `S24_LE` and the plug need nothing new, and a control found
in the card's list can be set by its full name today, if it is the first of that name.

Sources: the kernel's [USB formats](https://raw.githubusercontent.com/torvalds/linux/master/sound/usb/format.c), [USB
control names](https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/plain/sound/usb/mixer.c) and [what
happens to an open card that is unplugged](https://raw.githubusercontent.com/torvalds/linux/master/sound/core/init.c).

### 2. A repeatable test of the ear

`vansh_ear_score` (`src/ear.cyr`) returns one total. The figures in `state.md` (63 % for two sung notes) and the
changelog (4 % wrong answers) came from a program that is not in the repository, so nobody can check a change against
them. One run also proves little: two sung notes ranged from 50 to 61 % over four training seeds.

Write `programs/ear.cyr` (the folder is new). It trains with several fixed seeds, then hears 6,000 new clips from one
other fixed seed, half of them sung. It prints a table of what was made against what was heard, split into sung and
whistled, and the share of wrong spoken answers, as the mean and the spread over at least four seeds. Add the same by
strength of hiss and by the distance between the two notes: those two tables show the cause of an error.

- **First step:** build it on `vansh_ear_train`, `vansh_sound_make`, `vansh_sound_room` and `vansh_ear_hear`.
  `vansh_sound_make` picks sung or whistled itself, so it needs a way to be told.
- **Done when** two runs print the same table, and `state.md` quotes it.
- **For comparison** (four seeds, 2026-12-22): 85.0 % right overall, 8.9 % wrong spoken answers, two sung notes 54.6 %,
  two whistled notes 80.4 %. This mix of clips is harder than the one behind the 63 %, so the two cannot be compared.

### 3. Two sung notes

The ear's weakest sound. The cause is the picture it looks at (`src/features.cyr`). A window of 256 samples at 8 kHz
blurs together everything closer than about 125 Hz, and 24 bands put a sung fifth into one or two of them. Hiss is not
the cause: with almost none, two sung notes are still right only 49 to 64 % of the time. Distance is: 38 to 53 % when
the higher note is under 1.7 times the lower, 73 to 79 % when it is over 2.6 times.

**Add rows that say how strong each sung pitch is**, beside the bands. For 24 pitches from 80 to 700 Hz, add the
amplitudes at the first six harmonics, each weighted 0.85 of the one before, and take away those halfway between. This
is harmonic summation, used in pitch tracking. It needs a window of 512 samples. Measured on 2026-12-22, all on the same
clips:

| | Two sung notes | Seeds |
|---|---|---|
| Today | 54.6 % | 4 |
| Longer window only | 58.5 % | 4 |
| Longer window and pitch rows | 61.1 % (55 to 66) | 4 |
| The same, with 4 times the steps | 68.8 % | 2 |
| The same, with 4 times the clips as well | 72.9 % | 2 |
| 4 times the lesson, no pitch rows | 61.3 % | 2 |

With pitch rows falling slides also went from 86 to 95 %. The longest lesson reached 90.2 % overall with 6.1 % wrong
answers, but takes four times as long, so "Learn faster, then learn once" comes before it.

- **First step:** raise `VANSH_WINDOW` to 512, and add the pitch rows after `_vansh_bands`, scaled by their own loudest
  value. `VANSH_BINS` goes from 128 to 256, `VANSH_FEATURES` grows, `vansh_ear_default` must build its network for the
  wider picture, and `vansh_ear_hear` has the old size written out (`var picture: i64[288]`). The gate shares the window
  and the bins: `VANSH_GATE_LOW` and `VANSH_GATE_HIGH` are bin numbers, and `VANSH_GATE_FILL` and `VANSH_GATE_LATE`
  count the steps a window spans. Change all four, or give the gate a window of its own.
- **Done when**, on the repeatable test, two sung notes are right at least 60 % of the time with the present lesson,
  averaged over four seeds, or at least 65 % with 960 steps; no other sound falls by more than 2 points; and wrong
  answers do not rise. Watch whistles that are none of the four: they fell from 87.5 to 83.2 % in the runs above.
- **Tried in 0.2.0:** leaving out practice notes closer than a fifth, two networks that vote, a higher limit ([ADR
  0002](../adr/0002-listening-to-a-room.md), and the comments in `src/practice.cyr`).
- **Sources:** [SwiftF0](https://arxiv.org/html/2508.18440v1), a pitch network of 95,842 weights, is better in noise
  than the classic trackers (91.8 against 80.0 for pYIN and 71.4 for SWIPE at 10 dB), but is 14 times the size of
  vansh's network and trained on recordings. [Harmonic stacking](https://archives.ismir.net/ismir2017/paper/000085.pdf)
  is the same idea in music; that paper was not opened.

## After that

### 4. Learn faster, then learn once

Every start trains for about 8.5 s (`docs/benchmarks.md`). The lesson that is good at sung notes is four times as long.
Timed separately on a busy machine, making the clips took 1.8 s, the pictures 6.2 s (1.29 ms each) and the 240 steps
4.1 s. That is more than the whole lesson takes, so time the three again in one run first.

1. **A faster transform.** hisab's `num_fft` works out its factors again for every block. The first item on hisab's
   roadmap ends that: 12.7 µs in place of 31.4 at 256 points in a scratch copy (2026-12-22), with the same bits. vansh
   gets it by moving the hisab tag. A form that reads the factors from a table (`_numx_fft_tw` in `src/num_ext.cyr`,
   private today) would take 9.9 µs. It is on hisab's roadmap too, and waits there for a program that needs it: ask only
   if the first is not enough.
2. **Threads.** Clips and pictures do not depend on each other. Give each block of clips its own random stream, so the
   result is the same with any number of threads.
3. **Keep the trained ear** in the user's cache folder, in a file named after a hash of the recipe: features, clips,
   steps, seed, version. ADR 0002 already names this, and tula as the format. Weigh tula against a plain checked file,
   since there are only 7,013 numbers, and write a short ADR because vansh then writes a file. A file read back is
   outside data: check the length, the hash and that every number is finite, and train again if anything is wrong.

- **First step:** time the clips, the pictures and the steps in one run, and how much of a picture is `num_fft`. Threads
  and the cache do not wait for hisab.
- **Done when**, with the present lesson on the machine of `docs/benchmarks.md`, a first start takes under 3 s and a
  later one under 0.3 s after the dictionary is loaded, and a cut or altered file leads to a new lesson, never to a
  crash or a different ear.

### 5. Hums close to the hiss

A hum through the headset is hardly above its hiss, and goes unnoticed. The gate (`src/gate.cyr`) wants one pitch to
stand 10 dB above the room within 32 ms, and looks from 125 Hz up. A hum spreads its energy over several harmonics and
lasts most of a second, and the gate uses neither.

Add a second detector beside the first: a window of 128 ms every 10 ms, and for each pitch from 80 to 400 Hz the sum of
how far its first six harmonics stand above the room. In a Python copy of the gate (2026-12-22), half of all 0.8 s hums
were noticed at 10 dB below white hiss with today's rule and at about 15 dB below with this one; in pink hiss at 4 and
about 11 dB below. The new limit was about 1.5 dB looser, so expect 3.5 to 6 dB. More microphone gain does not help: it
raises the hiss too.

- **First step:** a test on `gate.cyr` itself that counts the hums noticed at each strength of hiss, since the numbers
  above come from a copy. Then compute the new measure beside `_vansh_gate_above`, and show both in `--meter` before
  letting it open the gate.
- **Done when** `tests/gate.tcyr` shows hums noticed at least 9 times in 10 at 12 dB below white hiss, nothing noticed
  in ten minutes of hiss alone, and nothing on a steady 50 or 60 Hz tone with its harmonics; the repeatable test shows
  the ear can name them at that strength; and the maintainer has hummed once and been answered.

### 6. Security pass before 1.0

It covers everything that takes outside data: WAV files, the microphone, card names, the command line, and the file that
keeps the trained ear. Do it after USB microphones and that file, or it has to be done twice.

`src/recording.cyr` already refuses sound data before its format, zero channels and other bit depths, cuts lengths that
are too large, and stops at 256 MB. Those need tests, not fixes. Look at chunk lengths near 2^32 and odd chunk sizes; at
control characters in card names, which go to the terminal; and at digital silence, full scale and a constant offset as
sound.

- **First step:** feed changed WAV headers through `vansh_recording_read` in `tests/hostile.fcyr`, built with
  `--bounds`.
- **Done when** there is a dated report in `docs/audit/`, the harness runs in CI, and each finding has a test.

## Waiting

- **Replies that take their full time.** svara's crossfades cut a reply to less than half its planned length. svara's
  roadmap has the fix, and after it one that turns the hissing consonants down. Both arrive with a new svara tag, and
  the ear learns "speech" from svara, so run the repeatable test again after each. After the first, replies and practice
  sentences are about twice as long: check the room in `src/tape.cyr` and the lengths in `src/practice.cyr`.
- **Listening while it speaks.** Waits for a person who wants to interrupt it. vansh does not listen during its reply
  and for 0.25 s after it (ADR 0002). Do not start with an echo canceller: microphone and speaker are usually two cards
  with two clocks, and [an echo filter does not settle while they drift apart](https://arxiv.org/html/2507.05399v1).
  vansh knows every sample it plays, so it can ignore the pitches of its own reply and react only to a sound that stands
  clear of them.

## Later

- **Words.** Speech recognition has no home in Cyrius yet; vansh will use one when there is. It stays on the arc plan
  as open work: `docs/development/planning/talk-loop.md` in the maintainer's agnosticos checkout.
- **A language model between ear and mouth**, in place of the reply table, served by hoosh.
- **agnos.** The program runs under the agnos emulator (mirshi) today. A microphone there needs a capture syscall: its
  sound band is output only.
- **agnoshi.** vansh is planned as its voice.

## Before 1.0

- [x] A person can hold an exchange through a microphone (2026-12-22, whistling)
- [x] Playback and capture verified on real hardware (2026-12-22, one machine)
- [ ] Security pass over everything that takes outside sound (`docs/audit/`)

## Looked at and not worth it

- **A longer lesson without a better picture:** 61 % on two sung notes, against 73 % with pitch rows.
- **A sound classifier trained elsewhere:** millions of numbers learned from other people's recordings. ADR 0002 says
  vansh learns only from sounds it makes.
- **Teaching the ear to answer "none of these" with an even spread** ([outlier
  exposure](https://arxiv.org/abs/1812.04606)): what matters most there is varied, lifelike near misses, and vansh
  already learns those as an answer of their own. Improve that set instead.
- **A limit of 0.6 in place of 0.3:** 77 % right answers against 91 % (ADR 0002).
- **dhvani's resampler for microphones:** a large library for one fixed filter.

## Small corrections to make

- `docs/development/state.md`, "Known upstream": add that svara's crossfades make replies play in less than half their
  planned time. That is a larger fault than "heard".
- `CHANGELOG.md`, [0.2.0], says `--hear` takes WAV files of 16, 24 or 32 bits. `vansh_recording_read` takes 16 and 32.
- vansh's binary holds shabdakosh's word list, which comes from the CMU Pronouncing Dictionary. Its licence asks a
  binary's documentation to carry the copyright notice, the conditions and the disclaimer, and no file here does. Copy
  the text from [its licence](https://raw.githubusercontent.com/cmusphinx/cmudict/master/LICENSE) and name it in the
  README's "License".
