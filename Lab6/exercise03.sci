exec(get_absolute_file_path("exercise03.sci") + "common.sci", -1);
w = linspace(-%pi, %pi, 2401);
X1 = 1 ./ (1 - 0.1 * exp(-%i*w));
X2 = dtft([1,1,1,1], 0:3, w);
spectrum(w, X1, "ex03a", "Bai 3(a): 0.1^n u(n)", "omega (rad/mau)");
spectrum(w, X2, "ex03b", "Bai 3(b): bon xung don vi", "omega (rad/mau)");
assert_near(X1, dtft(0.1.^(0:30), 0:30, w), 1d-12, "Exercise 3(a): DTFT direct sum");
assert_near(X2, 1+exp(-%i*w)+exp(-2*%i*w)+exp(-3*%i*w), 1d-12, "Exercise 3(b): finite polynomial");
