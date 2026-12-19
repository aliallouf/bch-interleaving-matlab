%% BCH(31,21) over a burst-error channel -- WITHOUT interleaving
close all; clear all; clc;

%% System parameters
m = 5;
N = 2^m - 1;        % codeword length = 31
K = 21;             % message length
% N-K = 10 parity bits, t = (N-K)/m = 2 correctable bit errors per codeword

%% Encoder / decoder objects
g = bchgenpoly(N, K);
bchEncoder = comm.BCHEncoder(N, K, g);
bchDecoder = comm.BCHDecoder(N, K, g);
err = comm.ErrorRate;

%% Frame format
message_per_frame = 10;
framelen     = K * message_per_frame;   % 210
enc_framelen = N * message_per_frame;   % 310
numFrames    = 1000;
burst_length = 5;                       % consecutive flipped bits

%% Simulation
for i = 1:numFrames
    frame = randi([0 1], framelen, 1);          % data
    enc_frame = bchEncoder.step(frame);         % channel encoding

    p = randi([1, enc_framelen - burst_length + 1], 1, 1);   % burst start
    enc_frame(p:p+burst_length-1) = ~enc_frame(p:p+burst_length-1);

    dec_frame = bchDecoder.step(enc_frame);     % channel decoding
    res = err.step(frame, dec_frame);           % [BER, errors, bits]
end

format longG
fprintf('Without interleaving: BER = %g  (%d errors / %d bits)\n', res(1), res(2), res(3));
