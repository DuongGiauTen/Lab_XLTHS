exec(get_absolute_file_path("exercise05.sci") + "common.sci", -1);
w = linspace(-%pi, %pi, 2401);
Y = (1+exp(-%i*w)) ./ (1-0.5*exp(-%i*w));
spectrum(w, Y, "ex05", "Bai 5: pho tin hieu dau ra", "omega (rad/mau)");
n = 0:80; x = 0.5.^n;
y = x + [0,x(1:$-1)];
assert_near(y, 3*x - 2*bool2s(n==0), 1d-14, "Exercise 5: time sequence");
assert_near(Y, dtft(y,n,w), 2d-12, "Exercise 5: DTFT of output");
csvWrite([n',y'],fullfile(OUTDIR,"ex05_sequence.csv"));
