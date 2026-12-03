exec(get_absolute_file_path("problem410.sci") + "common.sci", -1);
w=linspace(-%pi,%pi,4001); q=abs(w);
X=zeros(w);
X(find(q<=%pi/8))=2;
X(find(q>%pi/8 & q<=3*%pi/8))=1;
X(find(q>=6*%pi/8 & q<7*%pi/8))=1;
X(find(q>=7*%pi/8))=2;
n=-20:20; xd=zeros(n);
for k=1:length(n)
    m=n(k);
    if m==0 then
        xd(k)=7/8;
    else
        xd(k)=(sin(3*%pi*m/8)+sin(%pi*m/8)-sin(6*%pi*m/8)-sin(7*%pi*m/8))/(%pi*m);
    end
end
f=new_figure();
subplot(2,1,1); plot(w,X,"b-","thickness",2);
label_axes("Bai 4.10(d): pho da cho", "omega (rad/mau)", "X(omega)");
subplot(2,1,2); stem_plot(n,xd,"Tin hieu tu IDTFT", "n", "x(n)");
save_figure(f,"p410d");
csvWrite([n',xd'],fullfile(OUTDIR,"p410d_sequence.csv"));
csvWrite([w',X'],fullfile(OUTDIR,"p410d_spectrum.csv"));
ends=[0,%pi/8,3*%pi/8,6*%pi/8,7*%pi/8,%pi];
levels=[2,1,0,1,2];
for k=1:length(n)
    m=n(k);
    if m==0 then
        yi=sum(levels.*diff(ends))/%pi;
    else
        yi=sum(levels.*(sin(m*ends(2:$))-sin(m*ends(1:$-1))))/(%pi*m);
    end
    assert_near(xd(k),yi,2d-12,msprintf("Problem 4.10(d): n=%d",m));
end
