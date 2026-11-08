// Exercise 6: linear convolution; the first sample has n=0.
lab4_base=get_absolute_file_path("LAB4_Ex6.sci");
exec(lab4_base+"lab4_utils.sci",-1);
function lab4_linear(base)
    out=lab4_output(base);
    x=[1,2,-3,2,1]; h=[1,0,-1];
    Lx=length(x); Lh=length(h); Ly=Lx+Lh-1;
    // (b) Fold x(k), shift by n, multiply with h(k), and sum.
    y=zeros(1,Ly);
    for n=0:Ly-1
        for k=0:Lh-1
            q=n-k;
            if q>=0 & q<Lx then y(n+1)=y(n+1)+h(k+1)*x(q+1); end
        end
    end
    // (c) Outer-product matrix; sum anti-diagonals i+j=n+2.
    A=x'*h; y_matrix=zeros(1,Ly);
    for n=0:Ly-1
        for i=1:Lx
            for j=1:Lh
                if i+j==n+2 then y_matrix(n+1)=y_matrix(n+1)+A(i,j); end
            end
        end
    end
    // Equivalent Toeplitz form y = T_h*x.
    T=zeros(Ly,Lx);
    for i=1:Ly
        for j=1:Lx
            q=i-j;
            if q>=0 & q<Lh then T(i,j)=h(q+1); end
        end
    end
    y_toeplitz=(T*x')'; y_builtin=convol(x,h);
    lab4_check(y,[1,2,-4,0,4,-2,-1],1e-12,"Exercise 6 reference answer");
    lab4_check(y_matrix,y,1e-12,"Exercise 6 outer-product method");
    lab4_check(y_toeplitz,y,1e-12,"Exercise 6 Toeplitz method");
    lab4_check(y_builtin,y,1e-10,"Exercise 6 built-in convol");
    ex=abs(x).^2; ey=abs(y).^2;
    lab4_check(sum(ex),19,0,"Exercise 6 input energy");
    lab4_check(sum(ey),42,0,"Exercise 6 output energy");
    disp(y,"Linear convolution y(n):");
    mprintf("Exercise 6: Ex=%.0f, Ey=%.0f\n",sum(ex),sum(ey));
    csvWrite([(0:Ly-1)',[x,zeros(1,Ly-Lx)]',[h,zeros(1,Ly-Lh)]', ..
        y',y_matrix',y_builtin',[ex,zeros(1,Ly-Lx)]',ey'],out+"ex06_results.csv");
    csvWrite(T,out+"ex06_toeplitz.csv");
    f=lab4_figure(601,1200,850);
    subplot(2,2,1); lab4_stem(0:Lx-1,x,"Input x(n)","Amplitude");
    subplot(2,2,2); lab4_stem(0:Ly-1,y,"Linear output y(n)","Amplitude");
    subplot(2,2,3); lab4_stem(0:Lx-1,ex,"Sample energy of x(n); Ex=19","|x(n)|^2");
    subplot(2,2,4); lab4_stem(0:Ly-1,ey,"Sample energy of y(n); Ey=42","|y(n)|^2");
    lab4_export(f,out+"ex06_signals_energy.png");
endfunction
lab4_linear(lab4_base);
clear lab4_linear;
