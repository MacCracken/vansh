# Benchmarks

`cyrius bench tests/vansh.bcyr`, cyrius 6.7.24, x86_64 (AMD Ryzen 7 5800H), 2026-12-22, with other work running on the
machine.

| Step | Time |
|---|---|
| Make a clip | 612 us |
| A clip's features | 500 us |
| Hear a clip (features and network) | 810 us |
| One training step, 32 clips | 65 ms |
| Load the dictionary and the voice | 6.3 ms |
| Speak a reply | 10.4 ms |

Startup is the training: 48 steps and the 200-clip exam take about 3.5 s, measured by the program itself. Hearing a clip
and making its reply take about 11 ms, against 272 ms for the clip.
