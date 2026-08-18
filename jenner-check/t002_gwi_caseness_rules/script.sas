/* This bundle runs the repo's Kansas and CDC "caseness" decision rules --
   the two-tier domain-count / exclusion-override logic that IS this repo's
   core algorithm -- unmodified from GWI_(05)_KS_PartB3.sas,
   GWI_(06)_KS_PartB4.sas, and GWI_(08)_CDC_PartC2.sas. These three files
   contain no macro-array code and no dependency on ARRAY.sas/DO_OVER.sas;
   they take already-computed per-domain flags (which normally come from the
   repo's macro-driven symptom-to-domain steps, covered separately in t001)
   and turn them into the final KS_GWI / CDC_GWI caseness indicators. The
   synthetic domain-level dataset built in autoexec.sas stands in for that
   upstream input. */

*Creates the KS Symptom Criteria;
*Creates dataset GWI_PartB3 from GWI_PartB2;
*from GWI_(05)_KS_PartB3.sas;
data GWI_PartB3; set GWI_PartB2;
	KS_GWI_ModMult_SC=.;
		label KS_GWI_ModMult_SC = "Meets the Kansas GWI Symptom Criteria";
	%let  KS_domains = KS_Fatigue_ModMult, KS_Pain_ModMult, KS_Mood_ModMult, KS_GI_ModMult, KS_Resp_ModMult, KS_Skin_ModMult	;
	KS_domains_Yes = SUM(&KS_domains);	 *number of domains that are endorsed as moderate/severe or multiple;
	if KS_domains_Yes = . then KS_domains_Yes = 0; *if all are missing, the sum will be missing, but we want it to be zero;
	label KS_domains_Yes = "Numer of Kansas domains endorsed as yes";
	KS_domains_Miss = NMISS(&KS_domains);  *number of domains that could not be determined as Y/N for moderate/severe or multiple;
	label KS_domains_Miss = "Numer of Kansas domains that cannot be determined as yes or no";
	KS_domains_No = 6 - KS_domains_Yes - KS_domains_Miss; *Number of domains that are endorsed as not moderare/severe or multiple;
	label KS_domains_No = "Numer of Kansas domains endorsed as no";
	if KS_domains_Yes>= 3 then	KS_GWI_ModMult_SC=1; * IFF 3 domains marked yes then GWI caseness is yes;
		else if  KS_domains_No >= 4 then KS_GWI_ModMult_SC = 0;	*IFF there are at least 4 No domains, the GWI caseness is no;
		else KS_GWI_ModMult_SC = .; *otherwise we don't know enough to decide;
run;

*Calculates KS GWI Caseness;
*Creates dataset GWI_PartB4 from GWI_PartB3;
*from GWI_(06)_KS_PartB4.sas;
data GWI_PartB4; set GWI_PartB3;
	KS_GWI =0;
		label KS_GWI = "Kansas Gulf War Illness Caseness Indicator";
		format KS_GWI l_yesno.;
	if KS_Excl = 0 & KS_GWI_ModMult_SC = 1 then KS_GWI = 1;	 *Veterans with no exclusionary criteria who fit the symptoms criteria are marked 1; 
		else if KS_Excl = 1 & KS_GWI_ModMult_SC = 1 then KS_GWI = 0; *Veterans with exclusionary criteria who fit the symptoms criteria are marked 0;
		else if KS_Excl = 1 & KS_GWI_ModMult_SC = 0 then KS_GWI = 0; *Veterans with exclusionary criteria who don't fit the symptoms criteria are marked 0;
		else if KS_Excl = 0 & KS_GWI_ModMult_SC = 0 then KS_GWI = 0; *Veterans with no exclusionary criteria who don't fit the symptoms criteria are marked 0;
		else KS_GWI = . ;											  *All other veterans are marked missing;
run;

*Calculates CDC GWI Caseness: Any and Severe;
*Creates dataset GWI_PartC2 from GWI_PartC1;
*from GWI_(08)_CDC_PartC2.sas;
data GWI_PartC2; set GWI_PartC1;
	*Set up variables;
	CDC_GWI=.;
		label CDC_GWI = "Meets the CDC GWI Definition";
		format CDC_GWI l_yesno.;
	CDC_GWI_Sev=.;
		label CDC_GWI_Sev = "Meets the CDC GWI Definition, severe";
		format CDC_GWI_Sev l_yesno.;
	*Calculate CDC_GWI;
	%let  CDC_domains = CDC_Fatigue_Any, CDC_MuscSkel_Any, CDC_Mood_Any	;
	CDC_domains_Yes = SUM(&CDC_domains);	 *number of domains that are endorsed as yes;
		label CDC_domains_Yes = "Number of CDC domains endorsed as yes";
	CDC_domains_Miss = NMISS(&CDC_domains);  *number of domains that could not be determined as Y/N ;
		label CDC_domains_Miss = "Number of CDC domains that cannont be determined as yes or no";
	CDC_domains_No = 3 - CDC_domains_Yes - CDC_domains_Miss; *Number of domains that are endorsed as no;
		label CDC_domains_No = "Number of CDC domains endorsed as no";
	if CDC_domains_Yes >= 2 then CDC_GWI=1; * IFF 2 domains marked yes then GWI caseness is yes;
		else if  CDC_domains_No >= 2 then CDC_GWI = 0;	*IFF there are at least 2 No domains, the GWI caseness is no;
		else CDC_GWI = .; *otherwise we don't know enough to decide;
	*Calculate CDC_GWI_Sev;
	%let  CDC_domains_sev = CDC_Fatigue_Sev, CDC_MuscSkel_Sev, CDC_Mood_Sev	;
	CDC_domains_Yes_Sev = SUM(&CDC_domains_sev);	 *number of domains that are endorsed as severe;
		label CDC_domains_Yes_Sev = "Number of CDC severe domains endorsed as no";
	CDC_domains_Miss_Sev = NMISS(&CDC_domains_sev);  *number of domains that could not be determined as Y/N for severe;
		label CDC_domains_Miss_Sev = "Number of CDC severe domains that cannont be determined as yes or no";
	CDC_domains_No_Sev = 3 - CDC_domains_Yes_Sev - CDC_domains_Miss_Sev; *Number of domains that are endorsed as not severe;
		label CDC_domains_No_Sev = "Number of CDC severe domains endorsed as no";
	if CDC_domains_Yes_Sev >= 2 then CDC_GWI_Sev=1; * IFF 2 domains marked yes then GWI caseness is yes;
		else if  CDC_domains_No_Sev >= 2 then CDC_GWI_Sev = 0;	*IFF there are at least 2 No domains, the GWI caseness is no;
		else CDC_GWI_Sev = .; *otherwise we don't know enough to decide;
run;


*Sanity check -- shows the final Kansas and CDC caseness calls per synthetic respondent;
proc print data=GWI_PartB4 label noobs;
	var KS_Excl KS_domains_Yes KS_domains_No KS_GWI_ModMult_SC KS_GWI;
run;
proc print data=GWI_PartC2 label noobs;
	var CDC_domains_Yes CDC_domains_No CDC_GWI CDC_domains_Yes_Sev CDC_GWI_Sev;
run;
