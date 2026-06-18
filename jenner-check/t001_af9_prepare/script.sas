*******************************************************************************;
* Adapted from scripts/prepare-af9-for-nsrr.sas (Michael Rueschman, NSRR).    ;
* The original reads the AFOSR9 demographics CSV over a \\rfawin UNC path and  ;
* writes the release CSV to another UNC path. Those two I/O endpoints are the  ;
* only changes here: PROC IMPORT is replaced by an equivalent DATA step that   ;
* reads a small bundled sample with the same source columns, and PROC EXPORT   ;
* writes to a relative path. The PROC SORT and the demographic recode DATA     ;
* step (nsrrid / visit / sexn / ethnicity / race3) are the author's original.  ;
*******************************************************************************;
  %let release = 0.1.0.pre;

*******************************************************************************;
* pull in source data (sample stand-in for AFOSR9 demographics CSV) ;
*******************************************************************************;
  data af9demo_in;
    length subject_code $12 sex $1 ethnic_category $24 race $28;
    infile datalines dsd truncover;
    input subject_code $ sex $ ethnic_category $ race $
          study_year age height weight owl_lark_score;
    datalines;
AF9-001,f,not_hispanic_or_latino,white,2017,34,167.6,62.1,58
AF9-002,m,hispanic_or_latino,other,2017,41,178.2,81.4,42
AF9-003,m,not_hispanic_or_latino,black_or_african_american,2018,29,182.9,90.7,66
AF9-004,f,not_hispanic_or_latino,white,2018,52,160.0,70.3,37
AF9-005,m,not_hispanic_or_latino,white,2017,46,175.3,84.0,51
AF9-006,f,hispanic_or_latino,other,2019,38,162.6,58.9,49
AF9-007,m,not_hispanic_or_latino,black_or_african_american,2019,55,180.3,95.2,33
AF9-008,f,not_hispanic_or_latino,white,2018,27,170.1,64.5,71
;
  run;

  proc sort data=af9demo_in;
    by subject_code;
  run;

*******************************************************************************;
* prepare dataset ;
*******************************************************************************;
  data af9demo;
    length nsrrid visit 8.;
    set af9demo_in;

    nsrrid = 2400000 + _n_;
    visit = 1;

    *create sexn variable;
    if sex = 'f' then sexn = 2;
    else if sex = 'm' then sexn = 1;

    *create ethnicity variable;
    if ethnic_category = 'not_hispanic_or_latino' then ethnicity = 0;
    else if ethnic_category = 'hispanic_or_latino' then ethnicity = 1;

    *create race3 variable;
    if race = 'white' then race3 = 1;
    else if race = 'black_or_african_american' then race3 = 2;
    else if race = 'other' then race3 = 3;

    keep
      nsrrid
      visit
      study_year
      age
      sexn
      ethnicity
      race3
      height
      weight
      owl_lark_score
      ;
  run;

*******************************************************************************;
* export csv dataset for release ;
*******************************************************************************;
  proc export data=af9demo
    outfile="af9-dataset-&release..csv"
    dbms=csv
    replace;
  run;

  proc print data=af9demo;
  run;
