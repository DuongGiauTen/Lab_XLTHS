// Exercise 7: circular convolution; x repeats with period N.
lab4_base=get_absolute_file_path("LAB4_Ex7.sci");
exec(lab4_base+"lab4_utils.sci",-1);
function lab4_circular(base)
    out=lab4_output(base);
    x=[1,2,-3,2,1]; h=[1,0,-1,-1,1];
    N=length(x); M=length(h);
    // (b) Folding and shifting with a nonnegative modulo.
    y=zeros(1,N);
    for n=0:N-1
        for k=0:M-1
            q=lab4_pmod(n-k,N)+1;
            y(n+1)=y(n+1)+h(k+1)*x(q);
        end
    end
    // (c) N-by-M matrix, circulant when M=N.
    X=zeros(N,M);
    for n=0:N-1
        for k=0:M-1
            X(n+1,k+1)=x(lab4_pmod(n-k,N)+1);
        end
    end
    y_matrix=(X*h')';
    // Independent FFT check; periodize h if M is different from N.
    hp=zeros(1,N);
    for k=0:M-1
        q=lab4_pmod(k,N)+1; hp(q)=hp(q)+h(k+1);
    end
    y_fft=real(fft(fft(x).*fft(hp),1));
    linear=convol(x,h); wrapped=zeros(1,N);
    for n=0:length(linear)-1
        q=lab4_pmod(n,N)+1; wrapped(q)=wrapped(q)+linear(n+1);
    end
    lab4_check(y,[4,-4,-3,0,3],1e-12,"Exercise 7 reference answer");
    lab4_check(y_matrix,y,1e-12,"Exercise 7 matrix method");
    lab4_check(y_fft,y,1e-10,"Exercise 7 FFT method");
    lab4_check(wrapped,y,1e-10,"Exercise 7 wrapped linear convolution");
    ex=abs(x).^2; ey=abs(y).^2;
    lab4_check(sum(ex),19,0,"Exercise 7 input energy per period");
    lab4_check(sum(ey),50,0,"Exercise 7 output energy per period");
    disp(y,"One period of circular convolution y(n):");
    mprintf("Exercise 7: Ex_period=19, Ey_period=50, Px=3.8, Py=10\n");
    csvWrite([(0:N-1)',x',h',y',y_matrix',y_fft',ex',ey'],out+"ex07_results.csv");
    csvWrite(X,out+"ex07_circulant.csv");
    f=lab4_figure(701,1200,850);
    subplot(2,2,1); lab4_stem(0:N-1,x,"One period of x(n)","Amplitude");
    subplot(2,2,2); lab4_stem(0:N-1,y,"One period of y(n)","Amplitude");
    subplot(2,2,3); lab4_stem(0:N-1,ex,"Sample energy of x(n); Eperiod=19","|x(n)|^2");
    subplot(2,2,4); lab4_stem(0:N-1,ey,"Sample energy of y(n); Eperiod=50","|y(n)|^2");
    lab4_export(f,out+"ex07_signals_energy.png");
endfunction
lab4_circular(lab4_base);
clear lab4_circular;
