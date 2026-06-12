/* Fine and Gray Competing Risk Model: Obesity-related disease mortality
   Source: mainmodelscode_repository.sas (lines 118-146)
   Mock CWMb dataset replaces the large external CMS cohort.
   cause1: 0=censored, 1=obesity-related death, 2=non-obesity death
   eventcode=1 models the subdistribution hazard for obesity-related death */

proc format;
  value cause1ft 0='censored' 1='Obes' 2='NObes';
run;

data CWMb;
  informat racecat $20. educ $10. smoke $14. MStatus $1. alcohol $1.
           FTPever_baseline $1. Obesity $6. tertile $1.;
  input county2 followup_y censoredCW Obesity $ tertile $
        median50 age racecat $ educ $ smoke $ MStatus $
        alcohol $ Prcnt_black fpl_ratio FTPever_baseline $;
  datalines;
1001 5.2 0 Alive    2 2 55 NH_Caucasian <=HS Never_Smoker 1 1 0.12 2.1 0
1001 3.7 1 Obrel    1 1 62 NH_Black     >HS  Ever_Smoker  2 2 0.45 1.2 1
1001 8.1 0 Alive    3 2 48 Hispanic     >HS  Never_Smoker 1 1 0.23 3.5 0
1001 2.3 1 Notob    1 1 71 NH_Caucasian <=HS Ever_Smoker  1 2 0.10 1.0 1
1001 6.9 0 Alive    2 2 50 NH_Caucasian >HS  Never_Smoker 2 1 0.08 4.2 0
1002 4.5 1 Obrel    1 1 67 NH_Black     <=HS Ever_Smoker  1 1 0.58 0.9 0
1002 9.2 0 Alive    3 2 44 NH_Caucasian >HS  Never_Smoker 1 1 0.06 5.1 1
1002 1.8 1 Notob    1 1 78 Hispanic     <=HS Ever_Smoker  2 2 0.34 1.1 0
1002 7.3 0 Alive    2 2 53 NH_Caucasian >HS  Never_Smoker 1 1 0.14 2.8 0
1002 5.8 1 Obrel    1 1 60 NH_Black     >HS  Ever_Smoker  2 1 0.50 1.5 1
1003 6.6 0 Alive    3 2 46 NH_Caucasian >HS  Never_Smoker 1 1 0.09 3.9 0
1003 3.1 1 Notob    1 1 73 NH_Caucasian <=HS Ever_Smoker  1 2 0.11 1.3 1
1003 8.4 0 Alive    2 2 52 Hispanic     >HS  Never_Smoker 2 1 0.21 2.6 0
1003 2.9 1 Obrel    1 1 65 NH_Black     <=HS Ever_Smoker  1 1 0.47 0.8 0
1003 7.7 0 Alive    3 2 49 NH_Caucasian >HS  Never_Smoker 1 1 0.07 4.4 1
1004 4.2 1 Notob    1 1 69 NH_Caucasian <=HS Ever_Smoker  2 1 0.13 1.6 0
1004 9.0 0 Alive    2 2 42 NH_Black     >HS  Never_Smoker 1 1 0.55 3.2 1
1004 1.5 1 Obrel    1 1 80 NH_Caucasian <=HS Ever_Smoker  1 2 0.10 0.7 0
1004 6.3 0 Alive    3 2 57 Hispanic     >HS  Never_Smoker 1 1 0.19 3.0 0
1004 5.1 0 Alive    2 2 58 NH_Caucasian >HS  Never_Smoker 2 1 0.08 2.9 1
;

/* Recode Obesity status into competing risk cause1 indicator */
data CWMb;
  set CWMb;
  if Obesity ^= "Alive" and Obesity = "Obrel" then cause1 = 1;
  else if Obesity ^= "Alive" and Obesity = "Notob" then cause1 = 2;
  else if Obesity = "Alive" then cause1 = 0;
  format cause1 cause1ft.;
run;

/* Frequency check on cause categories */
proc freq data=CWMb;
  tables Obesity cause1;
run;

/* Fine and Gray model: subdistribution hazard for obesity-related death
   among walkability median groups, adjusting for demographics */
proc phreg data=CWMb;
  class median50(ref="1") racecat(ref="NH_Caucasian")
        alcohol(ref="1") educ(ref="<=HS")
        smoke(ref="Never_Smoker") MStatus(ref="1")
        FTPever_baseline(ref="0");
  model followup_y*cause1(0) = median50 age racecat educ smoke MStatus
        alcohol Prcnt_black fpl_ratio FTPever_baseline / eventcode=1 RL=WALD;
run;
