exec(get_absolute_file_path("problem42.sci") + "common.sci", -1);
A=1; a=1; F=linspace(-4,4,2401);
Xa=A ./ (a+%i*2*%pi*F);
Xb=2*a*A ./ (a^2+(2*%pi*F).^2);
spectrum(F,Xa,"p42a","Bai 4.2(a): ham mu mot phia","F (Hz)");
spectrum(F,Xb,"p42b","Bai 4.2(b): ham mu hai phia","F (Hz)");
assert_near(Xb,Xa+conj(Xa),1d-12,"Problem 4.2: bilateral split");
