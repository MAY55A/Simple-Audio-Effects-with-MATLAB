% Distortion effect
function [distorted] = distort(signal, threshold)
distorted = signal;
distorted(signal > threshold) = threshold;
distorted(signal < -threshold) = -threshold;
figure, plot(distorted), title("Signal With Distortion");
end

% Echo effect
function [echoed] = addEcho(signal, fs, delay, echoAmp)
delaySamples = round((delay/1000) * fs);
echoed = zeros(length(signal) + delaySamples, size(signal, 2));
echoed(1:length(signal), :) = signal;
echoed(delaySamples + (1:length(signal)), :) = echoed(delaySamples + (1:length(signal)), :) + echoAmp * signal;
figure, plot(echoed), title("Signal With Echo"); 
end

% Reverberation effect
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

% Chorus effect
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