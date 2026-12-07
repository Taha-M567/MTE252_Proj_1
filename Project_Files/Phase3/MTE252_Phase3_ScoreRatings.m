% MTE 252 Phase 3 - Listener scoring
clear; clc;
folder = fileparts(mfilename('fullpath'));
D = readtable(fullfile(folder,'MTE252_Phase3_Designs.csv'),'TextType','string');
R = readtable(fullfile(folder,'MTE252_Phase3_Listener_Ratings.csv'),'TextType','string');
criteria = {'WordUnderstanding','Clarity','Similarity','ListeningEffort'};
for k=1:4
    R.(criteria{k}) = str2double(string(R.(criteria{k})));
end
S = NaN(height(D),10);
completed = zeros(height(D),1);
for d=1:height(D)
    for c=1:10
        values = NaN(4,1);
        for l=1:4
            ix = find(R.Design==D.Design(d) & R.Clip==c & R.Listener==l);
            if numel(ix)~=1, continue; end
            v = [R.WordUnderstanding(ix),R.Clarity(ix),R.Similarity(ix),R.ListeningEffort(ix)];
            if c==4 || c==5
                v=v(2:3); weights=[0.5 0.5];
            else
                weights=[0.4 0.2 0.2 0.2];
            end
            if all(isfinite(v) & v>=1 & v<=5), values(l)=sum(v.*weights); end
        end
        completed(d)=completed(d)+sum(isfinite(values));
        if all(isfinite(values)), S(d,c)=mean(values); end
    end
end
overall=mean(S,2);
T=table(D.Design,D.Channels,completed,overall,S(:,9),S(:,10),'VariableNames',{'Design','Channels','CompletedOf40','OverallOutOf5','NoisyClip9','NoisyClip10'});
for c=1:10, T.(sprintf('Clip%d',c))=S(:,c); end
writetable(T,fullfile(folder,'MTE252_Phase3_Scores.csv'));
disp(T);
if any(~isfinite(overall))
    fprintf('Complete all five designs before selecting the final design.\n'); return
end
[~,best]=max(overall);
eligible=find(overall>=overall(best)-0.10 & S(:,9)>=S(best,9)-0.10 & S(:,10)>=S(best,10)-0.10);
[~,order]=sortrows([D.Channels(eligible),-overall(eligible)]);
chosen=eligible(order(1));
fprintf('Highest score: %s (%.3f)\n',D.Design(best),overall(best));
fprintf('Recommended: %s (%d channels, %.3f)\n',D.Design(chosen),D.Channels(chosen),overall(chosen));
out=fullfile(folder,'phase3_outputs_v2');
if ~isfolder(out), out=fullfile(folder,'phase3_outputs'); end
src=fullfile(out,['design_' char(D.Design(chosen))]);
dest=fullfile(out,'recommended_final_outputs');
if isfolder(src)
    if ~isfolder(dest), mkdir(dest); end
    old=dir(fullfile(dest,'*.wav'));
    for k=1:numel(old), delete(fullfile(dest,old(k).name)); end
    copyfile(fullfile(src,'*.wav'),dest);
else
    warning('Run MTE252_Phase3.m first.');
end
