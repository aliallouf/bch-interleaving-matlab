%% BCH(31,21) over a burst-error channel -- WITH random interleaving
close all; clear all; clc;

%% System parameters
m = 5;
N = 2^m - 1;        % 31
K = 21;
% t = (N-K)/m = 2 correctable bit errors per codeword

g = bchgenpoly(N, K);
bchEncoder = comm.BCHEncoder(N, K, g);
bchDecoder = comm.BCHDecoder(N, K, g);
err = comm.ErrorRate;

message_per_frame = 10;
framelen     = K * message_per_frame;   % 210
enc_framelen = N * message_per_frame;   % 310
numFrames    = 1000;
burst_length = 5;

for i = 1:numFrames
    frame = randi([0 1], framelen, 1);
    enc_frame = bchEncoder.step(frame);

    %% interleaving: bit i moves to position perm(i)
    perm = randperm(enc_framelen);
    int_frame = zeros(size(enc_frame));
    int_frame(perm) = enc_frame;

    %% burst error on the interleaved stream
    p = randi([1, enc_framelen - burst_length + 1], 1, 1);
    int_frame(p:p+burst_length-1) = ~int_frame(p:p+burst_length-1);

    %% deinterleaving: put every bit back at its original position
    deint_frame = int_frame(perm);

    %% decode the DEINTERLEAVED frame (not enc_frame!)
    dec_frame = bchDecoder.step(deint_frame);

    res = err.step(frame, dec_frame);
end

format longG
fprintf('With interleaving: BER = %g  (%d errors / %d bits)\n', res(1), res(2), res(3));
