// Shared plotting and numerical helpers for Lab 6.
funcprot(0);
global OUTDIR;
OUTDIR = getenv("LAB6_OUTPUT", fullfile(get_absolute_file_path("common.sci"), "output"));
if ~isdir(OUTDIR) then mkdir(OUTDIR); end

function X = dtft(x, n, w)
    X = matrix(x, 1, -1) * exp(-%i * matrix(n, -1, 1) * w);
endfunction

function p = phase_valid(X)
    p = %nan * ones(X);
    good = find(abs(X) > 1d-9 * max([1, max(abs(X))]));
    p(good) = atan(imag(X(good)), real(X(good)));
    jumps = find(abs(diff(p)) > %pi);
    if ~isempty(jumps) then p(jumps + 1) = %nan; end
endfunction

function f = new_figure()
    f = scf(); clf(f);
    f.visible = "off";
    f.figure_size = [1100, 760];
    f.background = color("white");
endfunction

function label_axes(tt, xx, yy)
    xtitle(tt, xx, yy);
    a = gca(); a.font_size = 3;
    a.title.font_size = 4;
    a.x_label.font_size = 3;
    a.y_label.font_size = 3;
    xgrid(color("gray"));
endfunction

function save_figure(f, name)
    global OUTDIR;
    xs2png(f, fullfile(OUTDIR, name + ".png"));
    close(f);
endfunction

function spectrum(v, X, name, tt, xx)
    global OUTDIR;
    f = new_figure();
    subplot(2,1,1); plot(v, abs(X), "b-", "thickness", 2);
    label_axes(tt + " - Pho bien do", xx, "Bien do");
    subplot(2,1,2); plot(v, phase_valid(X), "r-", "thickness", 2);
    label_axes(tt + " - Pho pha", xx, "Pha (rad)");
    save_figure(f, name);
    csvWrite([v', real(X)', imag(X)'], fullfile(OUTDIR, name + ".csv"));
endfunction

function stem_plot(v, x, tt, xx, yy)
    plot2d3(v, x, style=2);
    plot(v, x, "bo", "markerSize", 5);
    label_axes(tt, xx, yy);
endfunction

function y = sinc_norm(t)
    y = ones(t);
    q = find(abs(t) > 1d-14);
    y(q) = sin(%pi*t(q)) ./ (%pi*t(q));
endfunction

function assert_near(actual, expected, tol, label)
    err = max(abs(actual - expected));
    mprintf("%-38s error = %.3e\n", label, err);
    if err > tol then error("Numerical check failed: " + label); end
endfunction

