# vansh — Roadmap

> What comes next, in order. What is true now is in [`state.md`](state.md). The design is agnosticos's
> `docs/development/planning/talk-loop.md`.

## Next: finish the microphone

`--listen` answers a person whistling. What is left:

- **USB microphones.** They come as cards of their own, with their own rates and formats, and may be plugged in while
  vansh runs.
- **Hums.** Hear one through a microphone that passes it on, and see whether it is noticed and named.
- **Two sung notes**, the ear's weakest sound.

## Later

- **Words.** Speech recognition has no home in Cyrius yet; vansh will use one when there is.
- **A language model between ear and mouth**, in place of the reply table, served by hoosh.
- **agnos.** The program runs under the agnos emulator (mirshi) today. A microphone there needs a capture syscall: its
  sound band is output only.
- **agnoshi.** vansh is planned as its voice.

## Before 1.0

- [x] A person can hold an exchange through a microphone (2026-12-22, whistling)
- [x] Playback and capture verified on real hardware (2026-12-22, one machine)
- [ ] Security pass over everything that takes outside sound (`docs/audit/`)
