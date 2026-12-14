%DISTORT Apply hard clipping to an audio signal.
%   DISTORTED = DISTORT(SIGNAL, THRESHOLD) limits samples to the range
%   [-THRESHOLD, THRESHOLD]. SIGNAL may contain one or more channels.
%   The function also plots the resulting signal.
function [distorted] = distort(signal, threshold)
distorted = signal;
distorted(signal > threshold) = threshold;
distorted(signal < -threshold) = -threshold;
figure, plot(distorted), title("Signal With Distortion");
end

%ADDECHO Add one delayed copy of an audio signal.
%   ECHOED = ADDECHO(SIGNAL, FS, DELAY, ECHOAMP) adds a copy scaled by
%   ECHOAMP after DELAY milliseconds. FS is the sampling rate in hertz.
%   The output is extended to include the full echo and is also plotted.
function [echoed] = addEcho(signal, fs, delay, echoAmp)
delaySamples = round((delay/1000) * fs);
echoed = zeros(length(signal) + delaySamples, size(signal, 2));
echoed(1:length(signal), :) = signal;
echoed(delaySamples + (1:length(signal)), :) = echoed(delaySamples + (1:length(signal)), :) + echoAmp * signal;
figure, plot(echoed), title("Signal With Echo"); 
end

%REVERBERATE Create a simple reverberation from random delayed reflections.
%   REVERBERATED = REVERBERATE(SIGNAL, FS, NBREFLECTIONS, MAXDELAY,
%   AMPDECAY, CUTOFFDECAY) adds NBREFLECTIONS copies at random delays from
%   1 to MAXDELAY milliseconds. FS is in hertz. Each reflections
%   amplitude and low-pass cutoff are progressively reduced using AMPDECAY
%   and CUTOFFDECAY, respectively. The output is extended by MAXDELAY
%   milliseconds and plotted. Random delays mean results can vary per run.
function [reverberated] = reverberate(signal, fs, nbReflections, maxDelay, ampDecay, cutoffDecay)
addedSamples = round((maxDelay/1000) * fs);
reverberated = zeros(length(signal)+addedSamples, size(signal, 2));
reverberated(1:length(signal), :) = signal;
delays = sort(randi(maxDelay, nbReflections)) / 1000; % get random delays in seconds
for i = 1:nbReflections
    delay = delays(i);
    delaySamples = round(delay * fs);
    amplitude = power(ampDecay, i); % each reflection becomes quieter
    cutoffFrequency = (fs/4) * power(cutoffDecay, i);
    filteredSignal = lowpass(signal, cutoffFrequency, fs); % each reflection loses more high-frequency content
    reverberated(delaySamples+1: length(signal)+delaySamples, :) = reverberated(delaySamples+1: length(signal)+delaySamples, :) + amplitude * filteredSignal;
end
figure, plot(reverberated), title("Signal With Reverberation");
end

%ADDCHORUS Add a sinusoidally modulated delayed copy of an audio signal.
%   CHORUS = ADDCHORUS(SIGNAL, FS, BASEDELAY, DELAYDEPTH, FM, AMP) mixes
%   SIGNAL with a copy whose delay varies sinusoidally. FS is the sampling
%   rate in hertz; BASEDELAY and DELAYDEPTH are in seconds; FM is the
%   modulation frequency in hertz; AMP scales the delayed copy. Samples
%   without a corresponding earlier input sample are left unchanged.
%   The resulting signal is also plotted.
function [chorus] = addChorus(signal, fs, baseDelay, delayDepth, fm, amp)
samples = 1:length(signal);
t = samples / fs;
delaySignal = baseDelay + delayDepth * sin(2*pi*fm*t);
delaySamples = round(delaySignal * fs);
delayed = samples - delaySamples;
validInput = delayed(delayed > 0);
validOutput = samples(delayed > 0);
chorus = signal;
chorus(validOutput, :) = signal(validOutput, :) + amp * signal(validInput, :);
figure, plot(chorus), title("Signal With Chorus");  
end


%ADDVIBRATO Apply a sinusoidally modulated delay to an audio signal.
%   VIBRATO = ADDVIBRATO(SIGNAL, FS, BASEDELAY, DELAYDEPTH, FM) returns
%   the signal sampled at a varying delay. Unlike the preceding addChorus
%   function, which mixes the delayed copy with the original signal,
%   addVibrato replaces samples with delayed samples (keeping the original
%   where no earlier input sample is available). This varying delay changes
%   pitch over time rather than producing a layered voice. FS is the sampling
%   rate in hertz; BASEDELAY and DELAYDEPTH are in seconds; FM is in hertz.
%   The resulting signal is also plotted.
function [vibrato] = addVibrato(signal, fs, baseDelay, delayDepth, fm)
samples = 1:length(signal);
t = samples / fs;
delaySignal = baseDelay + delayDepth * sin(2*pi*fm*t);
delaySamples = round(delaySignal * fs);
delayed = samples - delaySamples;
validInput = delayed(delayed > 0);
validOutput = samples(delayed > 0);
vibrato = signal;
vibrato(validOutput, :) = signal(validInput, :);
figure, plot(vibrato), title("Signal With Vibrato");  
end

% Demo: read file, play and plot the original, then apply each
% effect in sequence. Each result is played and saved to the corresponding 
% subfolder of the results directory; press a key between effects to continue.
fileName = 'audio_4.wav';
[y, fs] = audioread(strcat('samples/', fileName));
figure, plot(y), title("Original Signal");
sound(y, fs)
waitforbuttonpress
distortedSignal = distort(y, 0.15);
sound(distortedSignal, fs);
audiowrite(strcat('results/distorted/', fileName), distortedSignal, fs);
waitforbuttonpress
echoSignal = addEcho(y, fs, 500, 0.5);
sound(echoSignal, fs);
audiowrite(strcat("results/echo/", fileName), echoSignal, fs);
waitforbuttonpress
reverberatedSignal = reverberate(y, fs, 20, 1000, 0.8, 0.95);
sound(reverberatedSignal, fs);
audiowrite(strcat("results/reverberated/", fileName), reverberatedSignal, fs);
waitforbuttonpress
chorusSignal = addChorus(y, fs, 0.02, 0.005, 1, 0.5);
sound(chorusSignal, fs);
audiowrite(strcat("results/chorus/", fileName), chorusSignal, fs);
waitforbuttonpress
vibratoSignal = addVibrato(y, fs, 0.01, 0.0005, 5);
sound(vibratoSignal, fs);
audiowrite(strcat("results/vibrato/", fileName), vibratoSignal, fs);