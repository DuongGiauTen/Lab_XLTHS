exec(get_absolute_file_path("problem49.sci") + "common.sci", -1);
w=linspace(-%pi,%pi,2401);
Xa=dtft(ones(1,6),0:5,w);
n=-4:4; xf=2-n/2; Xf=dtft(xf,n,w);
Xg=dtft(-2:2,-2:2,w);
spectrum(w,Xa,"p49a","Bai 4.9(a): u(n)-u(n-6)","omega (rad/mau)");
spectrum(w,Xf,"p49f","Bai 4.9(f): 2-n/2, |n|<=4","omega (rad/mau)");
spectrum(w,Xg,"p49g","Bai 4.9(g): n, |n|<=2","omega (rad/mau)");
D=1+2*(cos(w)+cos(2*w)+cos(3*w)+cos(4*w));
S=sin(w)+2*sin(2*w)+3*sin(3*w)+4*sin(4*w);
assert_near(Xf,2*D+%i*S,2d-12,"Problem 4.9(f): derivative form");
assert_near(Xg,-2*%i*(sin(w)+2*sin(2*w)),2d-12,"Problem 4.9(g): odd sequence");
// The bilateral sequence in 4.9(e) has no ordinary DTFT.
// Verify 4.9(d), the causal sinusoid, from its convergent sum.
alpha=0.6; w0=%pi/3; n=0:90;
Xd=alpha*sin(w0)*exp(-%i*w) ./ (1-2*alpha*cos(w0)*exp(-%i*w)+alpha^2*exp(-2*%i*w));
assert_near(Xd,dtft(alpha.^n .* sin(w0*n),n,w),2d-12,"Problem 4.9(d): causal sinusoid");
// 4.9(h) keeps only |n|<=M, exactly as stated.
A=1; M=3; n=-M:M;
Xh=dtft(A*(2*M+1-abs(n)),n,w);
rect=dtft(ones(1,2*M+1),n,w);
triangle=dtft(M+1-abs(n),n,w);
assert_near(Xh,A*(triangle+M*rect),2d-12,"Problem 4.9(h): finite support");
assert_near(Xh(1201),A*(3*M^2+3*M+1),2d-12,"Problem 4.9(h): DC value");
