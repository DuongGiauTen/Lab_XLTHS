exec(get_absolute_file_path("exercise04.sci") + "common.sci", -1);
w = linspace(-%pi, %pi, 2401);
H = 1 ./ (1 + 0.1*exp(-%i*w) + 0.2*exp(-2*%i*w));
spectrum(w, H, "ex04", "Bai 4: dap ung tan so he LTI", "omega (rad/mau)");
n = 0:120;
h = zeros(n); h(1) = 1; h(2) = -0.1;
for k=3:length(n)
    h(k) = -0.1*h(k-1) - 0.2*h(k-2);
end
assert_near(H, dtft(h,n,w), 2d-12, "Exercise 4: impulse recursion");
assert_near([H(1201),H($)], [1/1.3,1/1.1], 1d-12, "Exercise 4: DC and Nyquist");
