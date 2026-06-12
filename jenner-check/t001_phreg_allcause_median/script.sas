/* Cox Model: All-cause mortality by neighborhood walkability median
   Source: mainmodelscode_repository.sas (lines 12-16)
   Mock CWMB dataset replaces the large external CMS cohort.
   Variables: followup_y (time), censoredCW (event 0=alive),
   median50 (walkability above/below median, 1=low/2=high),
   age, racecat, educ, smoke, MStatus, alcohol,
   Prcnt_black, fpl_ratio, FTPever_baseline, county2 */

data CWMB;
  informat racecat $20. educ $10. smoke $14. MStatus $1. alcohol $1.
           FTPever_baseline $1.;
  input county2 followup_y censoredCW median50 age racecat $ educ $
        smoke $ MStatus $ alcohol $ Prcnt_black fpl_ratio FTPever_baseline $;
  datalines;
1001 5.2 0 2 55 NH_Caucasian <=HS Never_Smoker 1 1 0.12 2.1 0
1001 3.7 1 1 62 NH_Black >HS Ever_Smoker 2 2 0.45 1.2 1
1001 8.1 0 2 48 Hispanic >HS Never_Smoker 1 1 0.23 3.5 0
1001 2.3 1 1 71 NH_Caucasian <=HS Ever_Smoker 1 2 0.10 1.0 1
1001 6.9 0 2 50 NH_Caucasian >HS Never_Smoker 2 1 0.08 4.2 0
1002 4.5 1 1 67 NH_Black <=HS Ever_Smoker 1 1 0.58 0.9 0
1002 9.2 0 2 44 NH_Caucasian >HS Never_Smoker 1 1 0.06 5.1 1
1002 1.8 1 1 78 Hispanic <=HS Ever_Smoker 2 2 0.34 1.1 0
1002 7.3 0 2 53 NH_Caucasian >HS Never_Smoker 1 1 0.14 2.8 0
1002 5.8 1 1 60 NH_Black >HS Ever_Smoker 2 1 0.50 1.5 1
1003 6.6 0 2 46 NH_Caucasian >HS Never_Smoker 1 1 0.09 3.9 0
1003 3.1 1 1 73 NH_Caucasian <=HS Ever_Smoker 1 2 0.11 1.3 1
1003 8.4 0 2 52 Hispanic >HS Never_Smoker 2 1 0.21 2.6 0
1003 2.9 1 1 65 NH_Black <=HS Ever_Smoker 1 1 0.47 0.8 0
1003 7.7 0 2 49 NH_Caucasian >HS Never_Smoker 1 1 0.07 4.4 1
1004 4.2 1 1 69 NH_Caucasian <=HS Ever_Smoker 2 1 0.13 1.6 0
1004 9.0 0 2 42 NH_Black >HS Never_Smoker 1 1 0.55 3.2 1
1004 1.5 1 1 80 NH_Caucasian <=HS Ever_Smoker 1 2 0.10 0.7 0
1004 6.3 0 2 57 Hispanic >HS Never_Smoker 1 1 0.19 3.0 0
1004 5.1 0 1 58 NH_Caucasian >HS Never_Smoker 2 1 0.08 2.9 1
;
run;

/* Cox proportional hazards model: all-cause mortality by walkability median
   with robust sandwich covariance estimator clustered by county */
proc phreg data=CWMB covs(aggregate);
  class median50(ref="1") racecat(ref="NH_Caucasian")
        alcohol(ref="1") educ(ref="<=HS")
        smoke(ref="Never_Smoker") MStatus(ref="1")
        FTPever_baseline(ref="0");
  model followup_y*censoredCW(0) = median50 age racecat educ smoke
        MStatus alcohol Prcnt_black fpl_ratio FTPever_baseline / rl;
  id county2;
run;
