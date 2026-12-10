clear; close all; clc;

cfg = config();

matFile = fullfile(cfg.PHASE2_DIR, 'phase2_results.mat');
if ~exist(matFile, 'file')
    error(['"%s" not found. Run phase2.m first (with cfg.SAVE_MAT = true) ' ...
           'to generate the Phase 2 envelopes.'], matFile);
end
if ~exist(cfg.PHASE3_DIR, 'dir')
    mkdir(cfg.PHASE3_DIR);
end

% Load Phase 2 results: per-file envelopes and the bandpass bank (centre freqs)
S      = load(matFile, 'sounds', 'bpBank');
sounds = S.sounds;
bpBank = S.bpBank;

fprintf('Loaded Phase 2 results: %d file(s), %d channels.\n', ...
        numel(sounds), bpBank.nChannels);
for ch = 1:bpBank.nChannels
    fprintf('  Ch %2d: carrier %7.1f Hz\n', ch, bpBank.fCenter(ch));
end

% Resolve which file to plot if cfg.PLOT_ALL == false
plotBase = regexprep(cfg.PLOT_FILE, '(_mono16k)?\.[^.]*$', '');
if isempty(plotBase)
    plotBase = sounds(1).name;
end

for k = 1:numel(sounds)
    name = sounds(k).name;
    fs   = sounds(k).fs;
    x    = sounds(k).x;
    env  = sounds(k).env;
    fprintf('\n=== %s ===\n', name);

    [y, carriers, am] = synthesizeOutput(env, bpBank.fCenter, fs);

    % ---- Task 13: play the output sound and write it to a new file ----
    if cfg.PLAY_AUDIO
        fprintf('Playing output ...\n');
        playblocking(audioplayer(y, fs));
    end
    outFile = fullfile(cfg.PHASE3_DIR, [name '_ci_out.wav']);
    audiowrite(outFile, y, fs);
    fprintf('Written: %s\n', outFile);

    if cfg.PLOT_ALL || strcmpi(name, plotBase)
        plotPhase3(x, y, env, carriers, am, bpBank, fs, name, cfg.PHASE3_DIR);
    end
end

fprintf('\nPhase 3 complete: %d file(s) written to "%s".\n', ...
        numel(sounds), cfg.PHASE3_DIR);


% Phase 3 functions
function [y, carriers, am] = synthesizeOutput(env, fCenter, fs)
% Tasks 10 - 12 for one signal.
%   env     : envelopes from Task 8 (nSamples x nChannels)
%   fCenter : centre frequency of each bandpass filter (Hz)

[nSamples, nChannels] = size(env);
t = (0:nSamples-1)' / fs;

% ---- Task 10: one cosine per channel at the bandpass centre frequency,
%      with the same length as the rectified signals (cf. Task 3.7) ----
carriers = zeros(nSamples, nChannels);
for ch = 1:nChannels
    carriers(:, ch) = cos(2 * pi * fCenter(ch) * t);
end

% ---- Task 11: amplitude modulate each carrier with its channel envelope ----
am = env .* carriers;

% ---- Task 12: add all channels and normalise by the max absolute value ----
y = sum(am, 2);
if max(abs(y)) > 0
    y = y / max(abs(y));
end
end

function plotPhase3(x, y, env, carriers, am, bpBank, fs, name, outDir)
% Plots for the report: Tasks 10-11 on one channel, and input vs output.

% Tasks 10 - 11: lowest channel over a 50 ms window around its largest envelope
ch       = 1;
[~, iPk] = max(env(:, ch));
n0       = max(1, iPk - round(0.025 * fs));
n        = (n0:min(size(env, 1), n0 + round(0.05 * fs)))';
tms      = (n - 1) / fs * 1000;

fig = figure('Name', ['Tasks 10-11 (' name ')'], 'Position', [100 100 900 650]);
subplot(3, 1, 1);
plot(tms, env(n, ch), 'LineWidth', 1.2);
ylabel('Amplitude'); grid on; xlim([tms(1) tms(end)]);
title(sprintf('Envelope (Task 8), Ch %d: %.1f - %.1f Hz', ...
              ch, bpBank.edges(ch), bpBank.edges(ch + 1)));
subplot(3, 1, 2);
plot(tms, carriers(n, ch));
ylabel('Amplitude'); grid on; xlim([tms(1) tms(end)]); ylim([-1.1 1.1]);
title(sprintf('Task 10: carrier cos(2\\pi \\cdot %.1f \\cdot t)', bpBank.fCenter(ch)));
subplot(3, 1, 3);
plot(tms, am(n, ch)); hold on;
plot(tms, env(n, ch), 'k--', tms, -env(n, ch), 'k--'); hold off;
xlabel('Time (ms)'); ylabel('Amplitude'); grid on; xlim([tms(1) tms(end)]);
title('Task 11: amplitude-modulated carrier');
sgtitle(sprintf('Tasks 10-11 - %s', name), 'Interpreter', 'none');
print(fig, fullfile(outDir, ['task10_11_' name '.png']), '-dpng', '-r200');

% Task 13: input vs output waveform
t   = (0:length(x)-1)' / fs;
fig = figure('Name', ['Task 13 (' name ')'], 'Position', [140 140 900 560]);
subplot(2, 1, 1);
plot(t, x); grid on; xlim([0 t(end)]);
xlabel('Time (s)'); ylabel('Amplitude'); title('Input');
subplot(2, 1, 2);
plot(t, y); grid on; xlim([0 t(end)]);
xlabel('Time (s)'); ylabel('Amplitude');
title(sprintf('Output (%d channels, normalised)', bpBank.nChannels));
sgtitle(sprintf('Task 13: Input vs Output - %s', name), 'Interpreter', 'none');
print(fig, fullfile(outDir, ['task13_in_vs_out_' name '.png']), '-dpng', '-r200');
end
