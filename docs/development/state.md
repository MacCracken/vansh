# vansh — Current State

> Refreshed every release. Durable rules are in `CLAUDE.md`.

**0.3.0** (2026-12-30). Cyrius pin and library tags: `cyrius.cyml`.

## Works

- The loop from sound to spoken reply, with its own check, on x86_64 Linux. The aarch64 build under qemu and the agnos
  build under mirshi write the same WAV file, byte for byte.
- Playback, heard by ear on 2026-12-22: x86_64 Linux, HDMI to a monitor. (The first try was silent. vansh had chosen a
  muted analog card over the monitor, which is why it now chooses by what is connected.)
- `--listen`, with a person whistling into a gaming headset in the front socket of an x86_64 machine (2026-12-22). They
  tried it before and after the ear learned "none of these", and called the new one much better; nobody counted. Of
  eight clear whistles in a recording of the same person, it names five to seven, over six seeds, and none wrongly. The
  practice sounds were shaped with that recording in view, so it is not a fair test.
- `--listen` with a USB microphone: the maintainer's last test was with one, and it worked without issue (told on
  2026-12-30; nobody counted).
- The test suites on x86_64, with bounds checks on, and on aarch64 under qemu.

## Weak

- Two sung notes: right about 63 % of the time, against 89 to 100 % for every other kind of test sound. Low notes less
  than a fifth apart lie in one or two of the picture's bands.
- Hums through that headset are hardly above its hiss, and go unnoticed.

## Not verified

- A USB microphone unplugged while vansh listens, on a real one; and whether a hum passes through it. The maintainer's
  report named neither.
- Playback on any other kind of output: analog, USB. `tests/speaker.tcyr` has the choice and the calls to vani, on
  pretend cards.
- The agnos kernel itself, and its sound output.
- Real aarch64 hardware.

## Known upstream

- rosnet's convolutions take about five times as long as `src/conv.cyr` on a batch of 32 small pictures. That code
  belongs there.
- hisab's `num_fft` works out its factors anew at each call. It has a form with a table, private to it; with that,
  making the lesson's pictures would take less of the 7 s.
- shabda says "heard" as "heerd": the word is not in shabdakosh's dictionary and the spelling rules guess it wrong. The
  replies avoid it, and `tests/voice.tcyr` checks how each is pronounced.
- vani reaches a card's mixer switches by name only, so vansh cannot see the switch of an HDMI output after the first
  (vani's roadmap has it), nor whether an analog socket has a plug in it.
- The build warns `duplicate fn 'f64_is_finite'`: rosnet and the stdlib's `lib/math.cyr` both define it, and they agree.
