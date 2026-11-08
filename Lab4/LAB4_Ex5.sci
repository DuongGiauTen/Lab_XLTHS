// Exercise 5: IPCV investigation and a reproducible processing demo.
// Bundled Java handles image I/O when IPCV has not been installed.
lab4_base=get_absolute_file_path("LAB4_Ex5.sci");
exec(lab4_base+"lab4_utils.sci",-1);
function lab4_images(base)
    out=lab4_output(base);
    I=lab4_imread(base+"sampleimage.jpg"); G=lab4_gray(I);
    [rows,cols]=size(G); E=lab4_equalize(G);
    D=uint8(abs(double(E)-double(G)));
    // Separable 50x50 box filter with zero padding.
    Bdouble=conv2(conv2(double(G),ones(1,50)/50,"same"), ..
        ones(50,1)/50,"same");
    B=uint8(round(Bdouble));
    W=lab4_gray(lab4_imread(base+"watermark.png"));
    W=lab4_resize_nearest(W,rows,cols);
    alpha=0.2;
    marked=uint8(round((1-alpha)*double(G)+alpha*double(W)));
    lab4_check(sum(lab4_hist(G)),rows*cols,0,"Gray histogram pixel count");
    lab4_check(sum(lab4_hist(E)),rows*cols,0,"Equalized histogram pixel count");
    lab4_check(size(marked),size(G),0,"Watermark image dimensions");
    lab4_check(sum(ones(50,50)/2500),1,1e-12,"Box-filter kernel sum");
    patch=double(G(1:60,1:60));
    direct=conv2(patch,ones(50,50)/2500,"same");
    separable=conv2(conv2(patch,ones(1,50)/50,"same"),ones(50,1)/50,"same");
    lab4_check(direct,separable,1e-9,"Separable/direct 2-D convolution");

    lab4_copy_image_png(base+"sampleimage.jpg",out+"ex05_original.png");
    decoded=lab4_imread(out+"ex05_original.png");
    lab4_check(double(decoded),double(I),0,"Original RGB PNG pixel equality");
    f=lab4_figure(502,1200,900); names=["Red","Green","Blue"];
    for c=1:3
        subplot(3,1,c); counts=lab4_hist(I(:,:,c));
        bar(0:255,counts); xgrid();
        xtitle(names(c)+" channel histogram","Intensity","Pixel count");
        lab4_hist_axes();
    end
    lab4_export(f,out+"ex05_hist_rgb.png");

    f=lab4_figure(503,1250,820); f.color_map=gray(256);
    subplot(1,3,1); lab4_show(G,"Original grayscale");
    subplot(1,3,2); lab4_show(D,"Absolute difference");
    subplot(1,3,3); lab4_show(E,"Histogram equalized");
    lab4_export(f,out+"ex05_equalization.png");
    f=lab4_figure(504,1200,520);
    subplot(1,2,1); bar(0:255,lab4_hist(G));
    xtitle("Before equalization","Intensity","Pixel count"); xgrid();
    lab4_hist_axes();
    subplot(1,2,2); bar(0:255,lab4_hist(E));
    xtitle("After equalization","Intensity","Pixel count"); xgrid();
    lab4_hist_axes();
    lab4_export(f,out+"ex05_hist_equalization.png");

    f=lab4_figure(505,1000,820); f.color_map=gray(256);
    subplot(1,2,1); lab4_show(G,"Original grayscale");
    subplot(1,2,2); lab4_show(B,"50 x 50 box blur");
    lab4_export(f,out+"ex05_blur.png");
    f=lab4_figure(506,1250,820); f.color_map=gray(256);
    subplot(1,3,1); lab4_show(G,"Original grayscale");
    subplot(1,3,2); lab4_show(W,"Resized watermark");
    subplot(1,3,3); lab4_show(marked,"Alpha blend: alpha=0.2");
    lab4_export(f,out+"ex05_watermark.png");

    entG=lab4_entropy(G); entE=lab4_entropy(E);
    delta=mean(abs(double(E)-double(G)));
    mprintf("Image: %d x %d; gray entropy=%.6f; equalized entropy=%.6f\n", ..
        rows,cols,entG,entE);
    mputl(["metric,value";"rows,"+string(rows);"cols,"+string(cols); ..
        "pixels,"+string(rows*cols);"entropy_gray,"+msprintf("%.12g",entG); ..
        "entropy_equalized,"+msprintf("%.12g",entE); ..
        "equalization_mean_abs_change,"+msprintf("%.12g",delta)],out+"ex05_metrics.csv");
    mputl(["\newcommand{\ImageRows}{"+string(rows)+"}"; ..
        "\newcommand{\ImageCols}{"+string(cols)+"}"; ..
        "\newcommand{\ImagePixels}{"+string(rows*cols)+"}"; ..
        "\newcommand{\ImageEntropyBefore}{"+msprintf("%.4f",entG)+"}"; ..
        "\newcommand{\ImageEntropyAfter}{"+msprintf("%.4f",entE)+"}"; ..
        "\newcommand{\ImageMeanChange}{"+msprintf("%.3f",delta)+"}"],out+"image_metrics.tex");
endfunction
lab4_images(lab4_base);
clear lab4_images;
