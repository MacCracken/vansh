# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [0.3.1] - 2026-12-30

### Changed
- **shabda 3.6.0 and shabdakosh 3.5.0:** vansh no longer loads the dictionary when it starts, and takes 14 MB less memory. Its
  replies are the same, to the sample. The program grows from 1.44 to 1.56 MB.

## [0.3.0] - 2026-12-30

A USB microphone works, and vansh knows more than twice as many words to speak.

### Changed
- **shabdakosh and shabda 3.4.0** (3.2.0): 22,985 words, 10,617 before. vansh's own replies sound as they did, to the sample.
  The words are for the answers to come. The program grows from 1.04 to 1.44 MB.
- **The other libraries move with them:** svara 3.15.0, varna 2.7.0, goonj 2.4.0, naad 2.3.6, hisab 3.6.1, rosnet 1.5.0 and
  cmdit 1.5.3. The loop's own check is right about 177 of 200 new sounds, 176 before, with the same seed. The lesson took
  4.6 seconds where it took 6.1, in one run of each.

### Added
- `--listen` with a USB microphone: the maintainer tried one on 2026-12-30, and it worked without issue.
- `--listen` survives an unplugged microphone. It says so, looks for that same microphone once a second, and goes on
  when it is back, under whatever card number Linux gives it then. It learns the room afresh. A USB headset's speaker
  comes back with its microphone. A microphone that is there and does not work is opened again up to ten times before
  vansh gives up. Tested on pretend cards only.

### Fixed
- `--inputs` shows a USB microphone's gain and whether it is muted, and `--unmute` turns its recording on. A USB card
  calls them "Mic Capture Volume" and "Mic Capture Switch", and vansh asked only for the plain names. A card with
  several such pairs does not say which one is recorded, and still shows neither.
- **The CMU Pronouncing Dictionary's copyright notice** (`LICENSE-CMUDICT`, named in the README). The program holds
  shabdakosh's word list, which comes from that dictionary, and its licence asks a program's documentation to carry
  the notice. No release so far did; from the next one on it is published beside the program.

## [0.2.0] - 2026-12-22

vansh listens. It hears people through a microphone, and has learned to say nothing to what it does not know.

### Added
- `--listen`: a live conversation through the loudest sound input, until Ctrl-C. vansh learns what the room sounds like
  in its first second, notices a sound that stands out from that at any one pitch, and answers when it is over. It does
  not listen while it speaks, and it keeps no sound.
- `--hear FILE`: the same with a 48 kHz WAV file (16, 24 or 32 bits, up to 256 MB) in place of the microphone.
- `--inputs` lists the sound inputs and how loud each is; with `--unmute` it turns recording on where it is off.
  `--meter` shows the loudest one for ten seconds; with `--boost` it turns the microphone's amplifier up.
- "None of these": the ear has a fifth answer beside its four sounds, and vansh does not reply to it.

### Changed
- The ear learns from sounds that vary as a mouth, a room and a microphone do, on a picture of 12 steps of time by 24
  of pitch, with the room's hiss taken out. On 600 test sounds it had not met, in three strengths of hiss, it is right
  about 92 % (91.5 to 93.5 % over six seeds) and speaks a wrong answer to 4 %. The ear of 0.1.0 was right about 30 %
  and spoke a wrong answer to 69 %. The test sounds were made by a separate program, which is not in this repository.
- The lesson at startup takes about 7 s, or up to 14 s on a busy machine, up from 3.5 s: 240 steps on 4,800 sounds. The
  network has 7,013 parameters.
- `src/conv.cyr` has the convolutions. They give rosnet's numbers in about a fifth of the time on a batch of 32.
- The sounds vansh makes last 0.6 s, up from 0.27 s.

### Not verified
- Any microphone but one: a headset in the front socket of one x86_64 machine. USB microphones have not been tried.
- Humming through that headset, which passes on so little of a hum that it is hardly above the hiss.

## [0.1.0] - 2026-12-22

The talk loop, closed, without a microphone: vansh makes a sound, recognises it, and answers in words.

### Added
- Four generated sounds: a rising tone, a falling tone, two tones and a hum. Each clip has its own pitch, level, phase
  and noise.
- An ear: 16 x 16 mel features and a 5,348-parameter network on rosnet's layers, trained when vansh starts (48 steps of
  32 clips, about 3.5 s). It names 200 of 200 new clips from each of 60 seeds. Its gradients are checked against finite
  differences.
  A sample that is not a number counts as silence, and no sample counts as louder than 100 times full scale.
- A voice: each sound has a sentence, spoken through shabda and svara.
- It plays on an output somebody can hear: one with a monitor that takes sound if there is one, otherwise the first
  that is not muted. It prints which. `--outputs` lists them all, and `--card` and `--device` choose another.
- `--mute`, `--wav`, `--sound` and `--seed`. The exit status is 1 when a reply does not match its
  sound.

### Not verified
- Playback on anything but HDMI to a monitor, which is where it has been heard (x86_64 Linux).
- agnos and aarch64 hardware. Under emulation (mirshi, qemu) both builds write the same WAV file as x86_64 Linux, byte
  for byte.
