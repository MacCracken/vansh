# Benchmarks

`cyrius bench tests/vansh.bcyr`, cyrius 6.7.24, x86_64 (AMD Ryzen 7 5800H), 2026-12-22, with other work running on the
machine.

| Step | Time |
|---|---|
| Load the dictionary and the voice | 13 ms |
| The tables and sentences to practise on | 0.57 s |
| Make a clip, with its room | 387 us |
| The picture of 0.6 s of sound | 1.7 ms |
| Hear 0.6 s of sound (picture and network) | 3.9 ms |
| The lesson: 4,800 clips and 240 steps | 8.5 s |
| Speak a reply | 13 ms |

Startup is the lesson and the 200-clip exam. The program's own measure of the two is 7.2 to 7.5 s with six of them
running side by side, and up to 14 s with every core busy. Hearing a sound and making its reply take about 17 ms.

The convolutions of one training step, forward and back, on 32 pictures (mean of 20):

| | rosnet 1.4.2 | `src/conv.cyr` |
|---|---|---|
| First, 1 to 8 channels | 4.8 ms | 1.5 ms |
| Second, 8 to 16 channels | 29.6 ms | 5.2 ms |
