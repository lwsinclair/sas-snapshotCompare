/*  Metadata rename-list builder from snapshotCompare.sas (Rho, Inc.).

    Before merging two snapshots, the macro builds two space-delimited RENAME
    lists from column metadata so that every shared attribute column gets a
    "1" / "2" suffix (e.g. nvar = nvar1 on the current side, nvar = nvar2 on
    the previous side). The list-building expression -
    catx(' = ', name, cats(name, put(1, 3.))) selected INTO a separated-by
    macro variable from the column catalog - is reproduced here against a
    small column-metadata table that stands in for dictionary.columns.

    (The original selects both lists in one SELECT; here each list is built
    with its own SELECT INTO so the focus stays on the rename expression.)  */

%*Column metadata standing in for dictionary.columns of WORK.PATH1DATASETS.;
data Path1DatasetsCols;
    length name $32;
    input name $;
    datalines;
memname
nvar
nobs
size
created
modified
;
run;

%*Build the current-side rename list (suffix 1).;
proc sql noprint;
    select  catx(' = ', name, cats(name, put(1, 3.)))
      into :Path1Datasets separated by ' '
        from Path1DatasetsCols
          where name ne 'memname';
quit;

%*Build the previous-side rename list (suffix 2).;
proc sql noprint;
    select  catx(' = ', name, cats(name, put(2, 3.)))
      into :Path2Datasets separated by ' '
        from Path1DatasetsCols
          where name ne 'memname';
quit;

%put --> Path1Datasets rename list: &Path1Datasets;
%put --> Path2Datasets rename list: &Path2Datasets;

%*Materialise the lists into a dataset so the result is verifiable in output.;
data RenameLists;
    length side $5 list $200;
    side = 'Path1'; list = "&Path1Datasets"; output;
    side = 'Path2'; list = "&Path2Datasets"; output;
run;

title 'Rename lists built from column metadata';
proc print data = RenameLists noobs;
    var side list;
run;
