# 0002 — How it listens to a room

**Status**: Accepted
**Date**: 2026-12-22

## Context

A room is never silent, a cheap microphone hisses, and most of what is heard is not for vansh. The first ear was sure of
everything: it had only ever met its own four sounds.

## Decision

- **A sound is noticed by pitch, not by loudness.** Each of 112 pitches is compared with its own background. A
  person's whistles into a headset were 15 to 24 dB above the hiss at their own pitch, and at those moments only about
  2 dB above all the hiss together, never more than 6.
- **The background is learned in the first second, and taken out of the picture.** A sound that goes on for ten seconds
  becomes part of it, a fan say, and the earlier background comes back when it stops.
- **vansh waits for the end of a sound, and does not listen while it speaks.** It would answer itself.
- **"None of these" is something the network learns**, from near misses: a steady whistle, high then low, up and down,
  tunes, speech, knocks. A limit on how sure it must be did not do it alone: the first ear was sure and wrong.
- **It practises on made-up sounds, never on recordings of people.** Nobody's voice is in the repository, and there is
  still no weight file.
- **The limit is low, 0.3.** The ear is taught to doubt, and with five answers 0.3 is well above an even guess. On the
  sounds it was tuned with it gave the most right answers, 91 % with 5 % spoken wrongly. A limit of 0.6 gave 77 % with
  under 1 %, and is the number to raise if a wrong answer should cost more than silence.
- **The convolutions are vansh's own** (`src/conv.cyr`), held to rosnet's by a test. With rosnet's the lesson took 13 s
  or more, on a machine with other work.

## Consequences

- Startup takes 7 s. Saving the trained network would end that; tula has the format.
- The ear is as good as the made-up sounds are like real ones. A person's whistle turned out narrower and more curved
  than expected, and it took a recording to see it.
- Two people whistling at once, or music in the room, are not handled.

## Alternatives considered

- **Loudness alone**, the first version: many of a person's whistles into the headset went unnoticed.
- **Two networks that vote**: a small gain, for twice the training.
