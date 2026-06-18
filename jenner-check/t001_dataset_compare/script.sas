/*  Dataset-level comparison core from snapshotCompare.sas (Rho, Inc.).

    The full macro reads dataset metadata from dictionary.tables for two
    external SAS libraries (a "current" and a "previous" snapshot) and merges
    them by memname to flag new/missing datasets and traffic-light changes in
    nvar/nobs. Here the two metadata tables are supplied directly so the
    comparison engine - the MERGE by memname, the NewDatasets/MissingDatasets
    accumulation, and the metadata-disparity array logic - runs verbatim.   */

data Path1Datasets;
    length memname $32;
    input memname $ nvar nobs;
    datalines;
AE     12  340
DM     18   55
LB     24 1820
VS     10  600
EX      8  120
;
run;

data Path2Datasets;
    length memname $32;
    input memname $ nvar nobs;
    datalines;
AE     12  315
DM     17   55
LB     24 1750
VS     10  600
MH      9   88
;
run;

proc sort data = Path1Datasets; by memname; run;
proc sort data = Path2Datasets; by memname; run;

%*Compare dataset-level metadata (snapshotCompare.sas, Dataset-level section).;
data Datasets;
    merge Path1Datasets (in = a rename = (nvar = nvar1 nobs = nobs1))
          Path2Datasets (in = b rename = (nvar = nvar2 nobs = nobs2)) end = eof;
    by memname;

   *New and missing datasets;
    length     NewDatasets
           MissingDatasets $1000;
    retain     NewDatasets
           MissingDatasets;

    if a and not b then     NewDatasets = catx(', ',     NewDatasets, memname);
    if b and not a then MissingDatasets = catx(', ', MissingDatasets, memname);

    if eof then do;
        call symputx('NewDatasets',         NewDatasets);
        call symputx('MissingDatasets', MissingDatasets);
    end;

   *Dataset column;
    dataset = cats('<td bgcolor = "lightblue"><b><font face = "courier new">', memname, '</font></b></td>');

   *Metadata disparities traffic lighting;/*"*/
    array metadata  (*) $255 nvar  nobs ;
    array metadata1 (*)      nvar1 nobs1;
    array metadata2 (*)      nvar2 nobs2;

    do i = 1 to dim(metadata);
        if metadata1(i) gt metadata2(i)
            then metadata(i) = cats
                ('<td align = "center"><b><font face = "courier new" color = "green">'
                ,catx(' ('
                    ,putn(metadata1(i), vformat(metadata1(i)))
                    ,cats('+', put(metadata1(i) - metadata2(i), 8.), ')'))
                ,'</font></b></td>');
        else if metadata1(i) = metadata2(i)
            then metadata(i) = cats
                ('<td align = "center"><b><font face = "courier new" color = "black">'
                ,putn(metadata1(i), vformat(metadata1(i)))
                ,'</font></b></td>');
        else if metadata1(i) lt metadata2(i)
            then metadata(i) = cats
                ('<td align = "center"><b><font face = "courier new" color = "red">'
                ,catx(' ('
                    ,putn(metadata1(i), vformat(metadata1(i)))
                    ,cats(put(metadata1(i) - metadata2(i), 8.), ')'))
                ,'</font></b></td>');
    end;

    if a and b;
    keep memname nvar1 nobs1 nvar2 nobs2;
run;

%put --> NewDatasets:     &NewDatasets;
%put --> MissingDatasets: &MissingDatasets;

title 'Dataset-level metadata comparison (common datasets)';
proc print data = Datasets noobs;
    var memname nvar1 nvar2 nobs1 nobs2;
run;
