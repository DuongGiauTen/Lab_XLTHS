// Exercise 4: built-in audio processing; playback disabled by default.
lab4_base=get_absolute_file_path("LAB4_Ex4.sci");
exec(lab4_base+"lab4_utils.sci",-1);
function lab4_audio(base)
    out=lab4_output(base);
    [audio,Fs,bits]=wavread(base+"SampleAudio_StartFresh_30sec.wav");
    x=audio(1,:); Lsig=length(x); channels=size(audio,1);
    duration=Lsig/Fs; play_audio=%f;
    if play_audio then playsnd(x,Fs); end
    mprintf("Audio: %d Hz, %d bits, %d channels, %d samples/channel, %.3f s\n", ..
        Fs,bits,channels,Lsig,duration);
    f=lab4_figure(401,1200,760);
    subplot(2,1,1);
    step=max(1,floor(Lsig/20000)); q=1:step:Lsig;
    plot((q-1)/Fs,x(q)); xgrid();
    xtitle("First audio channel","Time (s)","Amplitude");
    subplot(2,1,2);
    spectrum=abs(fft(x-mean(x)))/Lsig;
    A=spectrum(1:floor(Lsig/2)+1); A(2:$-1)=2*A(2:$-1);
    frequencies=(0:length(A)-1)*Fs/Lsig;
    band=find(frequencies>=20 & frequencies<=8000);
    plot(frequencies(band),20*log10(max(A(band),1e-8)));
    xtitle("Single-sided amplitude spectrum","Frequency (Hz)","Amplitude (dBFS)");
    xgrid(); lab4_export(f,out+"ex04_waveform_spectrum.png");

    // STFT: 25 ms Hann windows, 50% overlap, 2048-point FFT.
    Lwin=round(0.025*Fs); hop=floor(Lwin/2); Nfft=2048;
    win=0.5-0.5*cos(2*%pi*(0:Lwin-1)/(Lwin-1));
    frames=1+floor((Lsig-Lwin)/hop);
    bins=floor(8000*Nfft/Fs)+1; S=zeros(frames,bins);
    for m=0:frames-1
        q=m*hop+(1:Lwin);
        segment=[x(q).*win,zeros(1,Nfft-Lwin)];
        a=abs(fft(segment))/sum(win); a(2:bins)=2*a(2:bins);
        S(m+1,:)=20*log10(max(a(1:bins),1e-8));
    end
    S=max(S,max(S)-80);
    centers=((0:frames-1)*hop+(Lwin-1)/2)/Fs;
    faxis=(0:bins-1)*Fs/Nfft;
    f=lab4_figure(402,1200,650); f.color_map=hot(128);
    Sgrayplot(centers,faxis,S);
    xtitle("STFT amplitude spectrogram","Time (s)","Frequency (Hz)");
    colorbar(min(S),max(S)); lab4_export(f,out+"ex04_spectrogram.png");

    encoded=lin2mu(x); reconstructed=mu2lin(encoded);
    err=x-reconstructed; rmse=sqrt(mean(err.^2)); maxerr=max(abs(err));
    snr=10*log10(sum(x.^2)/sum(err.^2));
    lab4_check(length(reconstructed),Lsig,0,"mu-law output length");
    if min(encoded)<0 | max(encoded)>255 then error("Invalid mu-law codes"); end
    wavwrite(reconstructed,Fs,16,out+"ex04_mu_reconstructed.wav");
    [roundtrip,fscheck]=wavread(out+"ex04_mu_reconstructed.wav");
    lab4_check(fscheck,Fs,0,"WAV output sampling rate");
    lab4_check(length(roundtrip),Lsig,0,"WAV output sample count");
    mprintf("mu-law: RMSE=%.8f, max error=%.8f, SNR=%.5f dB\n",rmse,maxerr,snr);
    mputl(["metric,value";"fs,"+string(Fs);"bits,"+string(bits); ..
        "channels,"+string(channels);"samples,"+string(Lsig); ..
        "duration,"+string(duration);"rmse,"+msprintf("%.12g",rmse); ..
        "max_error,"+msprintf("%.12g",maxerr);"snr_db,"+msprintf("%.12g",snr)], ..
        out+"ex04_metrics.csv");
    mputl(["\newcommand{\AudioFs}{"+string(Fs)+"}"; ..
        "\newcommand{\AudioSamples}{"+string(Lsig)+"}"; ..
        "\newcommand{\AudioBits}{"+string(bits)+"}"; ..
        "\newcommand{\AudioChannels}{"+string(channels)+"}"; ..
        "\newcommand{\AudioDuration}{"+msprintf("%.0f",duration)+"}"; ..
        "\newcommand{\AudioRMSE}{"+msprintf("%.6f",rmse)+"}"; ..
        "\newcommand{\AudioMaxError}{"+msprintf("%.6f",maxerr)+"}"; ..
        "\newcommand{\AudioSNR}{"+msprintf("%.3f",snr)+"}"],out+"audio_metrics.tex");
endfunction
lab4_audio(lab4_base);
clear lab4_audio;
