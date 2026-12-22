# 0001 — How the first loop is put together

**Status**: Accepted
**Date**: 2026-12-22

## Context

The loop's parts existed: attn11 had a network that tells four sounds apart, shabda and svara speak, vani plays.
Nothing joined them. agnosticos's talk-loop plan asked for a small program of its own, and named vansh for it.

## Decision

- **vansh trains its ear when it starts.** It takes about 3.5 s, needs no weight file, and leaves attn11 as it is.
- **The recipe is attn11's, the code is vansh's.** attn11 is a program, not a library. rosnet supplies the
  convolutions and the linear layer; the activation, the loss and the optimizer are here. The activation is ReLU, not
  attn11's GELU.
- **It answers in words**, through shabda and svara. The plan had tones, from before those two could speak.
- **The turn is not told what sound was made.** It gets samples. The program compares afterwards, and a test gives it an
  ear that is wrong to show the comparison can fail.
- **The WAV header is written here.** shravan, the codec library, would bring sankoch, the
  compression library, for 44 bytes.

## Consequences

- Every start costs those seconds. Saving the trained network (tula has the format) is there if they matter.
- attn11 and vansh now both turn sound into mel features and both carry a loss and an optimizer. The plan's rule is that
  a second user is when shared code moves to a library; that is a change for those libraries, not made here.
- The ear knows four generated sounds. It has no answer for anything else, so it cannot listen to a room yet.

## Alternatives considered

- **Inside attn11**: it would bring sound-card and speech libraries into a machine-learning reference.
- **Inside hoosh**: the right place for a language model's half of a later loop, not for this.
