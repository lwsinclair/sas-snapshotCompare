/*  Detail-parameter dispatch from snapshotCompare.sas (Rho, Inc.).

    The Detail parameter is a space-delimited list controlling which reports
    (dataset-, variable-, ID-level) the macro produces. The macro defines
    three regular expressions and uses %sysfunc(prxmatch(...)) to decide
    which report sections to generate:

        %let DSRegex  = (all|ds|data(set)?);
        %let VarRegex = (all|var(iable)?);
        %let IDRegex  = (all|id|subject);

    This bundle exercises that dispatch logic verbatim over a range of Detail
    values so the section selection is visible in the log.                  */

%macro detailDispatch(Detail);
    %local DSRegex VarRegex IDRegex;

  %*Define regular expressions for Detail parameter (snapshotCompare.sas).;
    %let DSRegex  = (all|ds|data(set)?);
    %let VarRegex = (all|var(iable)?);
    %let IDRegex  = (all|id|subject);

    %put --> Detail = &Detail;

  %*Check if dataset-level report is desired.;
    %if %sysfunc(prxmatch(/&DSRegex/i, &Detail))  %then %put %str(    --> dataset-level report selected.);
  %*Check if variable-level report is desired.;
    %if %sysfunc(prxmatch(/&VarRegex/i, &Detail)) %then %put %str(    --> variable-level report selected.);
  %*Check if ID-level report is desired.;
    %if %sysfunc(prxmatch(/&IDRegex/i, &Detail))  %then %put %str(    --> ID-level report selected.);
%mend detailDispatch;

%detailDispatch(ALL);
%detailDispatch(DATASET VARIABLE);
%detailDispatch(VAR);
%detailDispatch(ID);
%detailDispatch(SUBJECT);

%*Emit a tiny dataset so the run also produces tabular output.;
data DetailMatrix;
    length Detail $20 DS Var ID 3;
    input Detail $ DS Var ID;
    datalines;
ALL              1 1 1
DATASET_VARIABLE 1 1 0
VAR              0 1 0
ID               0 0 1
SUBJECT          0 0 1
;
run;

title 'Detail-to-report dispatch matrix';
proc print data = DetailMatrix noobs; run;
