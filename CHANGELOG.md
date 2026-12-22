# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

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
