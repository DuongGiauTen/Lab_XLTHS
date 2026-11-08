// Numerical checks supplement the analytical Z-transforms in the report.
lab4_base=get_absolute_file_path("LAB4_Ex1_3.sci");
exec(lab4_base+"lab4_utils.sci",-1);
function lab4_zchecks(base)
    out=lab4_output(base);
    z=0.7+0.1*%i; n=-2:2; x1=[2,-1,2,-3,4];
    direct1=sum(x1.*z.^(-n));
    formula1=2*z^2-z+2-3/z+4/z^2;
    lab4_check(direct1,formula1,1e-12,"Exercise 1 finite Z sum");
    z2=0.8+0.2*%i; n=0:400;
    direct2=sum((0.5.^n+0.4.^n).*z2.^(-n));
    formula2=1/(1-0.5/z2)+1/(1-0.4/z2);
    lab4_check(direct2,formula2,1e-12,"Exercise 2 convergent Z sum");
    np=0:400; nm=-1:-1:-400;
    direct3=sum(0.5.^np.*z.^(-np))+sum(0.9.^nm.*z.^(-nm));
    formula3=1/(1-0.5/z)-1/(1-0.9/z);
    simplified3=-0.4*z/((z-0.5)*(z-0.9));
    lab4_check(direct3,formula3,1e-12,"Exercise 3 bilateral Z sum");
    lab4_check(formula3,simplified3,1e-12,"Exercise 3 rational form");
    csvWrite([abs(direct1-formula1);abs(direct2-formula2); ..
        abs(direct3-formula3);abs(formula3-simplified3)],out+"ex01_03_errors.csv");
endfunction
lab4_zchecks(lab4_base);
clear lab4_zchecks;
