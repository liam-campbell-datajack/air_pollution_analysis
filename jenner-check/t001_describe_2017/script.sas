/* Sample rows taken from data/HoChiMinhCity_PM2.5_2017_12_MTD.csv, standing in for the PROC IMPORT step */
libname GP ".";

data GP.HoChiMinh2017;
	infile datalines dlm=',' dsd truncover;
	input Site :$20. Parameter :$20. Date__LT_ :datetime20. Year Month Day Hour
	      NowCast_Conc_ AQI AQI_Category :$40. Raw_Conc_ Conc__Unit :$6. Duration :$6. QC_Name :$10.;
	format Date__LT_ datetime20.;
	datalines;
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:01:00:00,2017,12,1,1,30.5,90,Moderate,35,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:02:00:00,2017,12,1,2,30.2,89,Moderate,30,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:03:00:00,2017,12,1,3,24.6,77,Moderate,19,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:04:00:00,2017,12,1,4,29.8,88,Moderate,35,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:05:00:00,2017,12,1,5,39.9,112,Unhealthy for Sensitive Groups,50,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:06:00:00,2017,12,1,6,37.4,106,Unhealthy for Sensitive Groups,35,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:07:00:00,2017,12,1,7,32.7,94,Moderate,28,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:08:00:00,2017,12,1,8,36.8,104,Unhealthy for Sensitive Groups,41,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:09:00:00,2017,12,1,9,46.9,129,Unhealthy for Sensitive Groups,57,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:10:00:00,2017,12,1,10,53.4,145,Unhealthy for Sensitive Groups,60,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:11:00:00,2017,12,1,11,55.2,150,Unhealthy for Sensitive Groups,57,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,01DEC2017:12:00:00,2017,12,1,12,57.6,152,Unhealthy,60,UG/M3,1 Hr,Valid
;
run;

ods noproctitle;
ods select attributes position;

title 'Data Structure for HoCHiMinh City 2017';
proc contents data=GP.HoChiMinh2017 order=varnum;
run;

proc print data=GP.HoChiMinh2017 (obs=15) obs="S.No." label n;
	title 'List Data for HCMC 2017 PM2.5 Concentrations';
run;

proc freq data=GP.HoChiMinh2017;
	tables Site QC_Name AQI_Category Parameter Conc__Unit Duration / nocum;
	title "Frequencies for Categorical Variables HCMC 2017";
run;

proc means data=GP.HoChiMinh2017 n nmiss min mean median max std;
	var Raw_Conc_ NowCast_Conc_ AQI;
	title "Descriptive Statistics for Numeric Variables HCMC 2017";
run;
