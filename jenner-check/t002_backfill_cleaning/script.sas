/* Sample rows taken from data/HoChiMinhCity_PM2.5_2018_12_MTD.csv and the 2019 file (including its -999 and N/A rows), standing in for the merged master dataset */
libname GP ".";

data GP.HoCHiMinh2016_2021_Master;
	infile datalines dlm=',' dsd truncover;
	input Site :$20. Parameter :$20. Date__LT_ :datetime20. Year Month Day Hour
	      NowCast_Conc_ AQI AQI_Category :$40. Raw_Conc_ Conc__Unit :$6. Duration :$6. QC_Name :$10.;
	format Date__LT_ datetime20.;
	datalines;
Ho Chi Minh City,PM2.5 - Principal,09DEC2018:19:00:00,2018,12,9,19,20.1,68,Moderate,22,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,09DEC2018:20:00:00,2018,12,9,20,17.8,63,Moderate,-999,UG/M3,1 Hr,Missing
Ho Chi Minh City,PM2.5 - Principal,10DEC2018:08:00:00,2018,12,10,8,9.9,41,Good,-999,UG/M3,1 Hr,Missing
Ho Chi Minh City,PM2.5 - Principal,10DEC2018:11:00:00,2018,12,10,11,11.4,48,Good,-999,UG/M3,1 Hr,Missing
Ho Chi Minh City,PM2.5 - Principal,04DEC2019:22:00:00,2019,12,4,22,40.2,112,Unhealthy for Sensitive Groups,34,UG/M3,1 Hr,Valid
Ho Chi Minh City,PM2.5 - Principal,04DEC2019:23:00:00,2019,12,4,23,-999,-999,N/A,34,UG/M3,1 Hr,Missing
Ho Chi Minh City,PM2.5 - Principal,05DEC2019:00:00:00,2019,12,5,0,-999,-999,N/A,34,UG/M3,1 Hr,Missing
Ho Chi Minh City,PM2.5 - Principal,05DEC2019:01:00:00,2019,12,5,1,-999,-999,N/A,34,UG/M3,1 Hr,Missing
Ho Chi Minh City,PM2.5 - Principal,05DEC2019:02:00:00,2019,12,5,2,-999,-999,N/A,45,UG/M3,1 Hr,Valid
;
run;

*-----------------Removing Invalid and Negative Values----------;
data work.HoChiMinh_master_intermediate;
	set GP.HoCHiMinh2016_2021_Master;
	if Raw_Conc_ < 0 then Raw_Conc_ = '.';
	if AQI < 0 then AQI = '.';
	if NowCast_Conc_ < 0 then NowCast_Conc_='.';
run;

******Back FIlling Macro****************;
%macro backfill(variable);
retain help_&variable;
if not missing(&variable)
then help_&variable = &variable;
else &variable = help_&variable;
drop help_&variable;
%mend;

data work.hochiminh2016_2021_missing_fixed;
set work.HoChiMinh_master_intermediate;
%backfill(Raw_Conc_);
%backfill(AQI);
%backfill(NowCast_Conc_);
run;

data GP.hochiminh2016_2021_cleaned;
set work.hochiminh2016_2021_missing_fixed;
if QC_Name='Missing' and Raw_Conc_^='.' and Raw_Conc_ >= 0 then QC_Name='Valid';
if AQI >= 0   and AQI <= 50  and AQI_Category='N/A' then AQI_Category = 'Good';
if AQI >= 51  and AQI <= 100 and AQI_Category='N/A' then AQI_Category = 'Moderate';
if AQI >= 101 and AQI <= 150 and AQI_Category='N/A' then AQI_Category = 'Unhealthy for Sensitive Groups';
if AQI >= 151 and AQI <= 200 and AQI_Category='N/A' then AQI_Category = 'Unhealthy';
if AQI >= 201 and AQI <= 300 and AQI_Category='N/A' then AQI_Category = 'Very Unhealthy';
if AQI >= 301 and AQI <= 500 and AQI_Category='N/A' then AQI_Category = 'Hazardous';
run;

*********************Analysing Categorical Variables***********;

title "Frequencies for Categorical Variables of Cleaned Dataset";

proc freq data=GP.hochiminh2016_2021_cleaned;
	tables QC_Name AQI_Category Year/ nocum plots=(freqplot);
run;

title "Frequencies for Categorical Variables of Cleaned Dataset";

proc freq data=GP.hochiminh2016_2021_cleaned;
	tables  Site Parameter Duration Conc__Unit/ nocum;
run;

*----------------------Analyze numerical variables-------------------;
title "Descriptive Statistics for Numeric Variables of Cleaned Dataset";

proc means data=GP.hochiminh2016_2021_cleaned n nmiss min mean median max std;
	var NowCast_Conc_ AQI Raw_Conc_;
run;

title;
