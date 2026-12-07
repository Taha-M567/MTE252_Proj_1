% MTE 252 Project - Group 22 - Phase 3 Final Design
% Emad Rahman, Taha Malik, Saahib Lall, Abdulaziz Abbas
% Design C: 32 logarithmic channels, 400 Hz envelope cutoff.
% Requires Signal Processing Toolbox.
clear; clc; close all;

folder = fileparts(mfilename('fullpath'));
audioFolder = fullfile(folder,'audio');
if ~isfolder(audioFolder)
    audioFolder = fullfile(folder,'..','audio');
end
out = fullfile(folder,'final_outputs');
if ~isfolder(out), mkdir(out); end

Fs = 16000;
N = 32;
cutoff = 400;
clips = {'speech_house_memories', 'speech_world_cup_interview', 'speech_lean_management', 'music_treasure_island', 'music_canon_in_d_major', 'speech_county_fair_interview', 'speech_loud_male', 'speech_loud_female', 'speech_background_noise', 'speech_many_voices_noise'};
edges = logspace(log10(100),log10(8000),N+1);

% Fourth-order Butterworth envelope lowpass, using SOS.
[zl,pl,gl] = butter(4,cutoff/(Fs/2),'low');
[sl,gl] = zp2sos(zl,pl,gl);

% Fourth-order Butterworth analysis filters.
S = cell(1,N);
G = zeros(1,N);
for k = 1:N
    if k == N
        [z,p,g] = butter(4,edges(k)/(Fs/2),'high');
    else
        [z,p,g] = butter(2,edges(k:k+1)/(Fs/2),'bandpass');
    end
    [S{k},G(k)] = zp2sos(z,p,g);
end

for i = 1:numel(clips)
    [x,originalFs] = audioread(fullfile(audioFolder,[clips{i} '.mp3']));
    x = sum(x,2);
    if originalFs ~= Fs
        x = resample(x,Fs,originalFs);
    end
    t = (0:numel(x)-1)'/Fs;
    y = zeros(size(x));

    % Rectify, lowpass, modulate, and sum the channel outputs.
    for k = 1:N
        e = gl*sosfilt(sl,abs(G(k)*sosfilt(S{k},x)));
        fc = sqrt(edges(k)*edges(k+1));
        y = y + e.*cos(2*pi*fc*t);
    end

    if any(~isfinite(y))
        error('Nonfinite output for %s',clips{i});
    end
    peak = max(abs(y));
    if peak > 0, y = y/peak; end
    audiowrite(fullfile(out,[clips{i} '_C.wav']),y,Fs);
    if i == 1, sound(y,Fs); end
    fprintf('Saved %s_C.wav\n',clips{i});
end
