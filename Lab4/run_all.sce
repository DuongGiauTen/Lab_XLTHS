// exec(".../LAB4_XLTHS_code/run_all.sce",-1)
mode(-1);
lab4_root=get_absolute_file_path("run_all.sce");
if ~isdir(lab4_root+"output/") then mkdir(lab4_root+"output/"); end
if isfile(lab4_root+"output/SUCCESS.txt") then mdelete(lab4_root+"output/SUCCESS.txt"); end
if isfile(lab4_root+"output/run_log.txt") then mdelete(lab4_root+"output/run_log.txt"); end
diary(lab4_root+"output/run_log.txt");
try
    mprintf("LAB 4 - %s\n",getversion());
    scripts=["LAB4_Ex1_3.sci","LAB4_Ex4.sci","LAB4_Ex5.sci", ..
        "LAB4_Ex6.sci","LAB4_Ex7.sci"];
    for lab4_k=1:size(scripts,"*")
        mprintf("\n--- %s ---\n",scripts(lab4_k));
        exec(lab4_root+scripts(lab4_k),-1);
    end
    mputl("ALL CHECKS PASSED - "+getversion(),lab4_root+"output/SUCCESS.txt");
    mprintf("\nALL LAB 4 CHECKS PASSED\n"); diary(0);
catch
    lab4_error=lasterror();
    mprintf("\nLAB 4 FAILED: %s\n",strcat(lab4_error," "));
    diary(0); error(lab4_error);
end
