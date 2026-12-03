// Execute all Lab 6 simulations and export report figures.
clear; clc;
lab6_code=get_absolute_file_path("run_all.sci");
lab6_output=getenv("LAB6_OUTPUT",fullfile(lab6_code,"output"));
if ~isdir(lab6_output) then mkdir(lab6_output); end
try
    diary(fullfile(lab6_output,"scilab_run.log"));
    jobs=["exercise03.sci";"exercise04.sci";"exercise05.sci";..
          "problem41.sci";"problem42.sci";"problem43.sci";..
          "problem44.sci";"problem45.sci";"problem49.sci";..
          "problem410.sci";"problem411.sci"];
    for j=1:size(jobs,"*")
        mprintf("\n=== %s ===\n",jobs(j));
        exec(lab6_code+jobs(j),-1);
    end
    mputl("All Lab 6 numerical checks passed.",fullfile(lab6_output,"SUCCESS.txt"));
    mprintf("\nLAB 6: ALL CHECKS PASSED\n");
    diary(0);
catch
    errtxt=lasterror();
    mprintf("LAB 6 ERROR: %s\n",strcat(errtxt," | "));
    mputl(matrix(errtxt,-1,1),fullfile(lab6_output,"FAILED.txt"));
    diary(0);
    error(strcat(errtxt," | "));
end
