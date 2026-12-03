exec(get_absolute_file_path("problem411.sci") + "common.sci", -1);
n=-6:4;
function v=x411(n)
    v=bool2s(n==-3)-bool2s(n==-1)+2*bool2s(n==0)+3*bool2s(n==1);
endfunction
xe=(x411(n+2)+x411(-n-2))/2;
xo=(x411(n)-x411(-n))/2;
y=xe-%i*xo;
f=new_figure();
subplot(2,1,1); stem_plot(n,real(y),"Bai 4.11: phan thuc cua y(n)","n","Re y(n)");
subplot(2,1,2); stem_plot(n,imag(y),"Bai 4.11: phan ao cua y(n)","n","Im y(n)");
save_figure(f,"p411");
w=linspace(-%pi,%pi,2401);
X=dtft([1,0,-1,2,3],-3:1,w);
Y=imag(X)+real(X).*exp(2*%i*w);
assert_near(dtft(y,n,w),Y,3d-12,"Problem 4.11: reconstructed DTFT");
csvWrite([n',real(y)',imag(y)'],fullfile(OUTDIR,"p411_sequence.csv"));
