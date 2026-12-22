# vansh — Roadmap

> What comes next, in order. What is true now is in [`state.md`](state.md). The design is agnosticos's
> `docs/development/planning/talk-loop.md`.

## Next: a live microphone (Linux)

Record through vani, cut the stream into clips where something is heard, and take a turn on each. New here: the
sliding window and deciding when a sound has started. The ear also needs a way to say "none of these", which the four
generated sounds never asked of it. Ends when a person can whistle a rising tone and be answered.

## Later

- **Words.** Speech recognition has no home in Cyrius yet; vansh will use one when there is.
- **A language model between ear and mouth**, in place of the reply table, served by hoosh.
- **agnos.** The program runs under the agnos emulator (mirshi) today. A microphone there needs a capture syscall: its sound band is
  output only.
- **agnoshi.** vansh is planned as its voice.

## Before 1.0

- [ ] A person can hold an exchange through a microphone
- [ ] Capture verified on real hardware (playback was, on 2026-12-22)
- [ ] Security pass over everything that takes outside sound (`docs/audit/`)
