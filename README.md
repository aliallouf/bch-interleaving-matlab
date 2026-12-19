# BCH Coding and Interleaving over a Burst-Error Channel (MATLAB)

Practical session 6 of *Advanced Cellular Systems* (Channel Coding and Interleaving). It simulates a BCH(31,21) code over a channel that corrupts 5 consecutive bits per frame, and measures the BER with and without interleaving.

## Setup
| Parameter | Value |
|---|---|
| Code | BCH(N=31, K=21), m = 5 |
| Parity bits | N-K = 10 |
| Correction capability | t = (N-K)/m = 2 bit errors per codeword |
| Frame | 10 codewords: 210 message bits, 310 coded bits |
| Frames | 1000 |
| Channel | one burst of 5 flipped bits at a random position per frame |

Requires MATLAB with the Communications Toolbox (`comm.BCHEncoder`, `comm.BCHDecoder`, `comm.ErrorRate`).

## Files
- `bch_no_interleaving.m`: baseline, the burst hits the coded frame directly.
- `bch_with_interleaving.m`: random interleaver before the channel, deinterleaver after it.
- `bch_compare.m`: both cases on identical data and bursts, sweeping burst length 1 to 10 and plotting BER.

## How the interleaver works
```matlab
int_frame(perm) = enc_frame;   % interleave:   bit i goes to position perm(i)
deint_frame = int_frame(perm); % deinterleave: bit i is read back from perm(i)
```
Both are the vectorised form of the loops shown in the slides.

## Results (1000 frames, burst = 5)
| Case | BER |
|---|---|
| No interleaving | about 0.023 (4812 errors / 210000 bits in one run) |
| Random interleaving | about 0.001 |

**Why.** A 5-bit burst usually lands inside one or two codewords, which can correct only 2 errors each, so the decoder fails. Interleaving spreads the 5 errors across the 10 codewords, so most codewords see 0 to 2 errors and are corrected. The BER is small but not exactly zero. About 8% of frames still have 3 or more of the 5 errors landing in the same codeword by chance, and that codeword fails.

## Common pitfall
Decode the **deinterleaved** frame. If you pass `enc_frame` to the decoder, it never saw the burst and the BER is trivially 0. That does not show that interleaving works.

## Run
```matlab
bch_no_interleaving
bch_with_interleaving
bch_compare
```
