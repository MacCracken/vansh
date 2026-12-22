# vansh — Current State

> Refreshed every release. Durable rules are in `CLAUDE.md`.

**0.1.0** (2026-12-22). Cyrius pin and library tags: `cyrius.cyml`.

## Works

- The loop from sound to spoken reply, with its own check, on x86_64 Linux. The aarch64 build under qemu and the agnos
  build under mirshi write the same WAV file, byte for byte.
- Playback, heard by ear on 2026-12-22: x86_64 Linux, HDMI to a monitor. (The first try was silent. vansh had chosen a
  muted analog card over the monitor, which is why it now chooses by what is connected.)
- The test suites on x86_64, with bounds checks on, and on aarch64 under qemu.

## Not verified

- Playback on any other kind of output: analog, USB. `tests/speaker.tcyr` has the choice and the calls to vani, on
  pretend cards.
- The agnos kernel itself, and its sound output.
- Real aarch64 hardware.

## Known upstream

- shabda says "heard" as "heerd": the word is not in shabdakosh's dictionary and the spelling rules guess it wrong. The
  replies avoid it, and `tests/voice.tcyr` checks how each is pronounced.
- vani reaches a card's mixer switches by name only, so vansh cannot see the switch of an HDMI output after the first
  (vani's roadmap has it), nor whether an analog socket has a plug in it.
- The build warns `duplicate fn 'f64_is_finite'`: rosnet and the stdlib's `lib/math.cyr` both define it, and they agree.
