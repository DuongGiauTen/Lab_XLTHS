// Shared helpers: no installation, global clear, or user-specific paths.
function out = lab4_output(base)
    out = base+"output/";
    if ~isdir(out) then mkdir(out); end
endfunction

function lab4_check(actual,expected,tolerance,label)
    delta = max(abs(matrix(actual,-1,1)-matrix(expected,-1,1)));
    if delta>tolerance then error(msprintf("FAIL %s: %.12g",label,delta)); end
    mprintf("PASS %s (max error %.3g)\n",label,delta);
endfunction

function r = lab4_pmod(a,n)
    r = a-n*floor(a/n); // Nonnegative remainder, including a<0.
endfunction

function f = lab4_figure(id,width,height)
    f = scf(id); clf(f); f.visible="off";
    f.figure_size=[width,height]; f.background=-2;
endfunction

function lab4_export(f,filename)
    xs2png(f,filename); close(f);
endfunction

function lab4_stem(n,v,label,ylabel_text)
    plot2d3(n,v,style=2); plot(n,v,"bo");
    a=gca(); a.font_size=3;
    a.data_bounds=[min(n)-0.5,min(0,min(v))-1;max(n)+0.5,max(v)+1];
    xtitle(label,"n",ylabel_text); xgrid();
endfunction

function I = lab4_imread(filename)
    // Prefer an already loaded IPCV. Otherwise use Scilab bundled Java.
    if exists("imread")<>0 then I=imread(filename); return; end
    jimport java.io.File;
    jimport javax.imageio.ImageIO;
    picture=ImageIO.read(File.new(filename));
    w=double(picture.getWidth()); hh=double(picture.getHeight());
    packed=double(picture.getRGB(0,0,w,hh,jnull(),0,w));
    packed(packed<0)=packed(packed<0)+2^32;
    opacity=modulo(floor(packed/2^24),256)/255;
    I=zeros(hh,w,3,"uint8");
    for c=1:3
        channel=modulo(floor(packed/2^(8*(3-c))),256);
        channel=round(opacity.*channel+(1-opacity)*255);
        I(:,:,c)=uint8(matrix(channel,w,hh)');
    end
    picture.flush();
endfunction

function G = lab4_gray(I)
    if size(I,3)==1 then G=uint8(I); return; end
    G=uint8(round(0.299*double(I(:,:,1))+ ..
        0.587*double(I(:,:,2))+0.114*double(I(:,:,3))));
endfunction

function counts = lab4_hist(I)
    counts=zeros(256,1);
    table=tabul(matrix(double(I),-1,1),"i");
    counts(table(:,1)+1)=table(:,2);
endfunction

function E = lab4_equalize(G)
    counts=lab4_hist(G); cdf=cumsum(counts);
    occupied=find(counts>0); c0=cdf(occupied(1));
    if size(G,"*")==c0 then E=G; return; end
    map=round(255*(cdf-c0)/(size(G,"*")-c0));
    map=max(0,min(255,map));
    E=uint8(matrix(map(matrix(double(G),-1,1)+1),size(G,1),size(G,2)));
endfunction

function R = lab4_resize_nearest(G,newrows,newcols)
    ri=1+floor((0:newrows-1)*size(G,1)/newrows);
    ci=1+floor((0:newcols-1)*size(G,2)/newcols);
    R=G(ri,ci);
endfunction

function lab4_copy_image_png(filename,outfile)
    // Decode/encode the original RGB file losslessly via the bundled JVM.
    // Avoid a Scilab 2026 true-color texture-export bug; no pixel changes.
    jimport java.io.File;
    jimport javax.imageio.ImageIO;
    picture=ImageIO.read(File.new(filename));
    written=ImageIO.write(picture,"png",File.new(outfile));
    if ~written then error("Could not encode original RGB image"); end
    picture.flush();
endfunction

function lab4_hist_axes()
    a=gca(); a.font_size=3;
    ticks=[0;64;128;192;255];
    a.x_ticks=tlist(["ticks","locations","labels"],ticks,string(ticks));
    a.sub_ticks=[0,0];
    a.data_bounds(1,1)=0; a.data_bounds(2,1)=255;
endfunction

function lab4_show(I,label)
    Matplot(I);
    a=gca(); a.isoview="on";
    a.axes_visible=["off","off","off"];
    a.title.font_size=4; xtitle(label);
endfunction

function e = lab4_entropy(G)
    p=lab4_hist(G)/size(G,"*"); p=p(p>0);
    e=-sum(p.*log2(p));
endfunction
