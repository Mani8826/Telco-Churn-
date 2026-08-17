/* Adapted from "SAS PROJECT.sas": the "VARAIBLES SELECTIONS FOR STUDY
   FRAMEWORK/CONCEPTUAL FRAMWORK" PROC SQL step that builds MS.SASPROJECT
   from MS.TELECO_CHURN, unmodified (same column list, same
   INPUT(...,BEST12.) re-typing of MonthlyRevenue/MonthlyMinutes, same
   WHERE CHURN NE "NA" filter). MS.TELECO_CHURN is rebuilt here from an
   inline sample of the repo's own CSV, with MonthlyRevenue/MonthlyMinutes
   read as character -- exactly as PROC IMPORT would have produced them --
   so the original script's INPUT() re-typing has real work to do. */

LIBNAME MS "./work";

DATA MS.TELECO_CHURN;
  INFILE DATALINES DSD DLM=',' MISSOVER;
  LENGTH Churn $3 CreditRating $10 Occupation $12 MaritalStatus $7
         ServiceArea $9 NewCellphoneUser $3 NotNewCellphoneUser $3
         MadeCallToRetentionTeam $3 RespondsToMailOffers $3
         MonthlyRevenue $8 MonthlyMinutes $8;
  INPUT CustomerID Churn $ IncomeGroup CreditRating $ Occupation $
        MaritalStatus $ MonthlyRevenue $ MonthlyMinutes $ DroppedCalls
        ServiceArea $ Handsets RetentionCalls NewCellphoneUser $
        NotNewCellphoneUser $ MadeCallToRetentionTeam $ PeakCallsInOut
        OffPeakCallsInOut TotalRecurringCharge DroppedBlockedCalls
        RespondsToMailOffers $;
DATALINES;
3000002,Yes,4,1-Highest,Professional,No,24,219,0.7,SEAPOR503,2,1,No,No,Yes,58,24,22,1.3,Yes
3000010,Yes,5,4-Medium,Professional,Yes,16.99,10,0.3,PITHOM412,2,0,Yes,No,No,5,1,17,0.3,Yes
3000014,NA,6,3-Good,Crafts,Yes,38,8,0,MILMIL414,1,0,Yes,No,No,1.3,3.7,38,0,No
3000022,No,6,,Other,No,82.28,1312,52,PITHOM412,9,0,Yes,No,No,555.7,303.7,75,59.7,Yes
3000026,Yes,9,1-Highest,Professional,Yes,17.14,0,0,OKCTUL918,4,0,No,Yes,No,0,0,17,0,Yes
3000030,No,1,3-Good,Other,Yes,.,682,9,OKCTUL918,3,0,Yes,No,No,33.3,53,52,10.7,No
3000038,No,9,1-Highest,Self,Yes,31.66,26,0,OKCTUL918,2,0,No,Yes,No,1.7,1.7,30,1,Yes
3000042,No,6,1-Highest,Professional,No,62.13,98,0,OKCOKC405,3,0,Yes,No,No,7.7,7.3,66,0.3,Yes
3000046,No,9,1-Highest,Other,Yes,35.3,24,0,SANMCA210,4,0,Yes,No,No,9.3,1.7,35,0,No
3000050,No,5,3-Good,Professional,No,81,1056,0,PITHOM412,9,0,Yes,No,No,0,0,75,0,No
3000054,No,7,1-Highest,Other,Unknown,25.23,2,0,SANMCA210,2,0,Yes,No,No,0.7,0.7,25,0,No
3000058,No,3,4-Medium,Other,No,212.51,1972,9,SLCSLC801,10,0,Yes,No,No,351.7,128.7,85,9,Yes
3000062,No,1,3-Good,Other,Unknown,42.56,270,3.3,OKCOKC405,5,0,No,Yes,No,62.3,18,37,5,No
3000066,No,3,3-Good,Other,Unknown,63.02,.,5,SLCSLC801,3,0,No,Yes,No,141.3,14.3,60,5,Yes
3000078,No,1,3-Good,Other,No,50.97,162,1.7,MILMIL414,4,0,Yes,No,No,19.3,42.3,70,2,Yes
3000082,Yes,6,1-Highest,Professional,Unknown,172.44,1978,7.3,LOULOU502,4,1,No,No,Yes,718,60.3,100,25.3,Yes
3000102,No,9,1-Highest,Other,Unknown,29.99,47,0.3,SLCSLC801,3,0,Yes,No,No,22,3.3,30,0.3,Yes
3000118,No,0,3-Good,Other,Unknown,30.26,34,0,SANMCA210,2,0,Yes,No,No,14.3,0,30,0,No
3000122,Yes,9,1-Highest,Other,No,24.49,42,0,KCYKCK913,3,0,No,Yes,No,3,0.7,17,0,No
3000126,No,3,4-Medium,Other,Unknown,30,94,2,SANMCA210,2,0,Yes,No,No,26.3,19.3,30,3.7,No
3000130,No,5,1-Highest,Professional,Yes,35.55,139,0,OKCOKC405,4,0,No,Yes,No,27.3,15.3,35,0.7,Yes
3000134,No,7,1-Highest,Professional,Yes,21.15,46,1.3,KCYNEW316,2,0,Yes,No,No,7,14,17,4.3,Yes
3000138,No,9,1-Highest,Other,Yes,28.5,66,0.3,SLCSLC801,2,0,No,Yes,No,31.7,6.3,30,0.3,No
3000142,No,7,1-Highest,Other,Unknown,99.91,1194,11,KCYKCM816,4,0,No,Yes,No,370,65.7,75,16,No
3000146,No,9,1-Highest,Other,Yes,30,156,2,KCYKCM816,5,0,Yes,No,No,61.7,14.7,30,4,Yes
;
RUN;

*VARAIBLES SELECTIONS FOR STUDY FRAMEWORK/CONCEPTUAL FRAMWORK;
PROC SQL;
 CREATE TABLE MS.SASPROJECT AS
 SELECT CustomerID,
		Churn,
		IncomeGroup,
		CreditRating,
		Occupation,
		MaritalStatus,
		INPUT(MonthlyRevenue,BEST12.) AS MonthlyRevenue,
		INPUT(MonthlyMinutes,BEST12.) AS MonthlyMinutes,
		DroppedCalls ,
		ServiceArea ,
		Handsets,
		RetentionCalls,
        NewCellphoneUser,
		NotNewCellphoneUser,
		MadeCallToRetentionTeam,
		PeakCallsInOut,
		OffPeakCallsInOut,
		TotalRecurringCharge,
		DroppedBlockedCalls,
		RespondsToMailOffers
 FROM MS.TELECO_CHURN
 WHERE CHURN NE "NA"
 ;
 QUIT;

PROC CONTENTS DATA=MS.SASPROJECT;
RUN;

PROC PRINT DATA=MS.SASPROJECT(OBS=10);
RUN;
