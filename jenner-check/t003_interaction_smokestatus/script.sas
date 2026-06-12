/* Interaction model data prep: smoking status binary + interaction terms
   Source: mainmodelscode_repository.sas (lines 502-548)
   Mock smokingstatus dataset replaces the external CMS cohort subset.
   Demonstrates how the study creates interaction terms for effect modification
   analysis (walkability x smoking status) on all-cause mortality. */

data smokingstatus;
  informat racecat $20. educ $10. smokemiss $14. MStatus $1.
           alcohol $1. FTPever_baseline $1.;
  input county2 followup_y censoredCW median50 walk_sd1 tertile age
        racecat $ educ $ smokemiss $ MStatus $
        alcohol $ Prcnt_black fpl_ratio FTPever_baseline $;
  datalines;
1001 5.2 0 2 0.8 2 55 NH_Caucasian <=HS Never_Smoker 1 1 0.12 2.1 0
1001 3.7 1 1 -0.4 1 62 NH_Black >HS Ever_Smoker 2 2 0.45 1.2 1
1001 8.1 0 2 1.1 3 48 Hispanic >HS Never_Smoker 1 1 0.23 3.5 0
1001 2.3 1 1 -0.7 1 71 NH_Caucasian <=HS Ever_Smoker 1 2 0.10 1.0 1
1001 6.9 0 2 0.9 2 50 NH_Caucasian >HS Never_Smoker 2 1 0.08 4.2 0
1002 4.5 1 1 -0.6 1 67 NH_Black <=HS Ever_Smoker 1 1 0.58 0.9 0
1002 9.2 0 2 1.3 3 44 NH_Caucasian >HS Never_Smoker 1 1 0.06 5.1 1
1002 1.8 1 1 -0.9 1 78 Hispanic <=HS Ever_Smoker 2 2 0.34 1.1 0
1002 7.3 0 2 0.7 2 53 NH_Caucasian >HS Never_Smoker 1 1 0.14 2.8 0
1002 5.8 1 1 -0.3 1 60 NH_Black >HS Ever_Smoker 2 1 0.50 1.5 1
1003 6.6 0 2 1.0 3 46 NH_Caucasian >HS Never_Smoker 1 1 0.09 3.9 0
1003 3.1 1 1 -0.5 1 73 NH_Caucasian <=HS Ever_Smoker 1 2 0.11 1.3 1
1003 8.4 0 2 1.2 2 52 Hispanic >HS Never_Smoker 2 1 0.21 2.6 0
1003 2.9 1 1 -0.8 1 65 NH_Black <=HS Ever_Smoker 1 1 0.47 0.8 0
1003 7.7 0 2 1.5 3 49 NH_Caucasian >HS Never_Smoker 1 1 0.07 4.4 1
1004 4.2 1 1 -0.2 1 69 NH_Caucasian <=HS Ever_Smoker 2 1 0.13 1.6 0
1004 9.0 0 2 1.1 2 42 NH_Black >HS Never_Smoker 1 1 0.55 3.2 1
1004 1.5 1 1 -1.0 1 80 NH_Caucasian <=HS Ever_Smoker 1 2 0.10 0.7 0
1004 6.3 0 2 0.6 3 57 Hispanic >HS Never_Smoker 1 1 0.19 3.0 0
1004 5.1 0 1 0.3 2 58 NH_Caucasian >HS Never_Smoker 2 1 0.08 2.9 1
;
run;

/* Recode smoking status to binary (0=Never, 1=Ever) for interaction terms */
data smokingstatus;
  set smokingstatus;
  if smokemiss = "Never_Smoker" then smkcat = 0;
  else if smokemiss = "Ever_Smoker" then smkcat = 1;
run;

proc freq data=smokingstatus;
  tables smokemiss smkcat;
run;

/* Create interaction terms for effect modification analysis */
data smokingstatus;
  set smokingstatus;
  walk_sd1_smkcat  = walk_sd1 * smkcat;
  tertile_smkcat   = tertile * smkcat;
  median50_smkcat  = median50 * smkcat;
run;

/* Cox model: walkability x smoking status interaction on all-cause mortality */
proc phreg data=smokingstatus covs(aggregate);
  class median50(ref="1") smkcat(ref="0") racecat(ref="NH_Caucasian")
        educ(ref="<=HS") alcohol(ref="1")
        MStatus(ref="1") FTPever_baseline(ref="0") / param=ref;
  model followup_y*censoredCW(0) = median50 smkcat median50_smkcat
        age racecat educ MStatus alcohol Prcnt_black fpl_ratio
        FTPever_baseline / rl;
  id county2;
run;
