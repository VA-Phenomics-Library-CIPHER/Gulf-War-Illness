/* autoexec.sas -- setup for t002_gwi_caseness_rules
   Loads formats from GWI_(01)_Setup.sas, then builds a small synthetic
   domain-level dataset in place of the output of this repo's macro-driven
   symptom-to-domain steps (GWI_(02) through GWI_(04) and GWI_(07)), which
   depend on the ARRAY/DO_OVER macro library and are covered separately in
   t001. Every value below is fabricated to exercise each branch of the
   caseness rules -- no real veteran or patient data anywhere in this bundle. */

options obs=100; /* cap input rows for the captured run */

%let missing_values= . .a .b .c .d .e .f .g .h .g ;
%let multiple_answers= .b ;
%let missing_values_notb = . .a .c .d .e .f .g .h .g ;
%let yes_var = 1 ;
%let no_var = 0 ;
%let mild_var = 0 ;
%let moderate_var = 1 ;
%let severe_var = 2;

*Creates formats for yesno, rate, and revised rate;
*from GWI_(01)_Setup.sas;
proc format;
		value l_yesno
			&no_var= "No"
			&yes_var= "Yes" 
			. = "Missing"
			;
		value l_Rate
			&mild_var="Mild"
			&moderate_var="Moderate"
			&severe_var="Severe"
			. = "Missing"
			&multiple_answers = "Multiple answers"
			;
		value  l_RevisedRate
			0="No, None"
			1="Yes, Mild"
			2="Yes, Moderate"
			3="Yes, Severe"
			. = "Missing"
			&multiple_answers = "Yes, multiple answers"
			;
		run;

data GWI_PartB2_and_PartC1_stub;
  /* Synthetic domain-level inputs standing in for the output of the repo's
     macro-driven domain-calculation steps (GWI_(02)-(04) and (07)), which
     depend on the third-party %ARRAY/%DO_OVER macro library. All values below
     are fabricated to exercise each branch of the caseness rules in
     GWI_(05)_KS_PartB3, GWI_(06)_KS_PartB4, and GWI_(08)_CDC_PartC2 --
     clear case, clear non-case, exclusion override, and indeterminate/missing. */
  input KS_Excl KS_Fatigue_ModMult KS_Pain_ModMult KS_Mood_ModMult KS_GI_ModMult KS_Resp_ModMult KS_Skin_ModMult CDC_Fatigue_Any CDC_MuscSkel_Any CDC_Mood_Any CDC_Fatigue_Sev CDC_MuscSkel_Sev CDC_Mood_Sev ;
  datalines;
0 1 1 1 0 0 0 1 1 1 1 1 0
0 0 0 0 0 0 0 0 0 0 0 0 0
1 1 1 1 0 0 0 0 0 0 0 0 0
0 1 0 0 0 0 0 1 1 0 0 0 0
0 . . . . . . . . . . . .
0 0 0 0 0 . . 0 0 . 0 0 .
;
run;

*Rename the stub dataset to GWI_PartB2 and GWI_PartC1 so the two unmodified;
*downstream files below (which each read one of these as their SET source);
*can run against it unchanged;
data GWI_PartB2; set GWI_PartB2_and_PartC1_stub; run;
data GWI_PartC1; set GWI_PartB2_and_PartC1_stub; run;
