% MTE 252 Project - Phase 3 (Tasks 10-16)
% Requires Signal Processing Toolbox.
clear; clc; close all;
folder = fileparts(mfilename('fullpath'));
Fs = 16000;
out = fullfile(folder,'phase3_outputs');
designs = readtable(fullfile(folder,'MTE252_Phase3_Designs.csv'),'TextType','string');
clips = {'speech_house_memories', 'speech_world_cup_interview', 'speech_lean_management', 'music_treasure_island', 'music_canon_in_d_major', 'speech_county_fair_interview', 'speech_loud_male', 'speech_loud_female', 'speech_background_noise', 'speech_many_voices_noise'};
if ~isfolder(out), mkdir(out); end
results = table('Size',[0 3],'VariableTypes',{'string','string','double'},'VariableNames',{'Design','Clip','EnvelopeCorrelation'});
for i = 1:numel(clips)
    [x,originalFs] = audioread(fullfile(folder,'..','audio',[clips{i} '.mp3']));
    x = sum(x,2);
    if originalFs ~= Fs
        x = resample(x,Fs,originalFs);
    end
    t = (0:numel(x)-1)'/Fs;
    for d = 1:height(designs)
        N = designs.Channels(d);
        id = char(designs.Design(d));
        cutoff = designs.EnvelopeHz(d);
        if designs.Spacing(d) == "log"
            edges = logspace(log10(100),log10(8000),N+1);
        else
            edges = linspace(100,8000,N+1);
        end
        [bl,al] = butter(4,cutoff/(Fs/2),'low');
        y = zeros(size(x));
        env = zeros(numel(x),N);
        B = cell(1,N); A = cell(1,N);
        for k = 1:N
            if k == N
                [b,a] = butter(4,edges(k)/(Fs/2),'high');
            else
                [b,a] = butter(2,edges(k:k+1)/(Fs/2),'bandpass');
            end
            B{k}=b; A{k}=a;
            env(:,k) = filter(bl,al,abs(filter(b,a,x)));
            if designs.Spacing(d) == "log"
                fc = sqrt(edges(k)*edges(k+1));
            else
                fc = mean(edges(k:k+1));
            end
            carrier = cos(2*pi*fc*t);
            y = y + env(:,k).*carrier;
        end
        peak = max(abs(y));
        if peak > 0, y = y/peak; end
        dest = fullfile(out,['design_' id]);
        if ~isfolder(dest), mkdir(dest); end
        audiowrite(fullfile(dest,[clips{i} '_' id '.wav']),y,Fs);
        if i == 1 && d == 1, sound(y,Fs); end
        % Bonus: energy-weighted envelope correlation.
        w = zeros(1,N); r = zeros(1,N);
        skip = min(numel(x)-1,round(0.1*Fs));
        for k = 1:N
            p = movmean(env(:,k),round(0.02*Fs));
            q = movmean(filter(bl,al,abs(filter(B{k},A{k},y))),round(0.02*Fs));
            p = p(skip+1:end); q = q(skip+1:end);
            w(k) = sum(p.^2);
            p = p-mean(p); q = q-mean(q);
            den = sqrt(sum(p.^2)*sum(q.^2));
            if den > 1e-12, r(k) = sum(p.*q)/den; end
        end
        similarity = NaN;
        if sum(w)>0, similarity = sum(w.*r)/sum(w); end
        results(end+1,:) = {string(id),string(clips{i}),similarity};
        fprintf('Design %s | %s | %.3f\n',id,clips{i},similarity);
    end
end
writetable(designs,fullfile(out,'designs.csv'));
writetable(results,fullfile(out,'envelope_similarity.csv'));
