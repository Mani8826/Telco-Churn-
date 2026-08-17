/* Adapted from "SAS PROJECT.sas": the %OUTDETECTION macro definition
   (PROC MEANS quartiles -> DATA step limits -> PROC SQL cartesian join ->
   DATA step classification -> PROC SQL filter -> PROC PRINT), body
   unmodified. The repo calls %OUTDETECTION; with no arguments at the very
   end of the script, so DATA=/VARNAME= are empty there and the macro
   never really runs against data -- this bundle supplies the missing
   caller args (DATA=MS.SASPROJECT, VARNAME=MonthlyRevenue) so the macro's
   own logic actually executes, which is the point of the bundle.
   MS.SASPROJECT is rebuilt from an inline sample of the repo's own CSV. */

LIBNAME MS "./work";

DATA MS.SASPROJECT;
  INFILE DATALINES DSD DLM=',' MISSOVER;
  LENGTH Churn $3 CreditRating $10 Occupation $12 MaritalStatus $7
         ServiceArea $9 NewCellphoneUser $3 NotNewCellphoneUser $3
         MadeCallToRetentionTeam $3 RespondsToMailOffers $3;
  INPUT CustomerID Churn $ IncomeGroup CreditRating $ Occupation $
        MaritalStatus $ MonthlyRevenue MonthlyMinutes DroppedCalls
        ServiceArea $ Handsets RetentionCalls NewCellphoneUser $
        NotNewCellphoneUser $ MadeCallToRetentionTeam $ PeakCallsInOut
        OffPeakCallsInOut TotalRecurringCharge DroppedBlockedCalls
        RespondsToMailOffers $;
DATALINES;
3000002,Yes,4,1-Highest,Professional,No,24,219,0.7,SEAPOR503,2,1,No,No,Yes,58,24,22,1.3,Yes
3000010,Yes,5,4-Medium,Professional,Yes,16.99,10,0.3,PITHOM412,2,0,Yes,No,No,5,1,17,0.3,Yes
3000014,No,6,3-Good,Crafts,Yes,38,8,0,MILMIL414,1,0,Yes,No,No,1.3,3.7,38,0,No
3000022,No,6,4-Medium,Other,No,82.28,1312,52,PITHOM412,9,0,Yes,No,No,555.7,303.7,75,59.7,Yes
3000026,Yes,9,1-Highest,Professional,Yes,17.14,0,0,OKCTUL918,4,0,No,Yes,No,0,0,17,0,Yes
;
RUN;

*OUTLIER DETECTION;
%MACRO OUTDETECTION(DATA= , VARNAME =);
PROC MEANS DATA = &DATA. MAXDEC=2 N P25 P75 QRANGE;
  VAR &VARNAME.  ;
OUTPUT OUT=MS.SASPROJECT_O P25= Q1 P75=Q3 QRANGE=IQR;
RUN;
data MS.TEMP_O;
SET MS.SASPROJECT;
 LOWER_LIMIT = Q1- (3*IQR);
  UPPER_LIMIT = Q3 +(3*IQR);
RUN;
PROC PRINT DATA= MS.TEMP_O;
RUN;
*CARTESIAN PRODUCT;
PROC SQL;
 CREATE TABLE MS.SASPROJECT_O1 AS
 SELECT A.*,B.LOWER_LIMIT,B.UPPER_LIMIT
 FROM &DATA. AS A ,MS.TEMP_O AS B
 ;
 QUIT;
 DATA MS.SASPROJECT_O2;
 SET MS.SASPROJECT_O1;
 IF &VARNAME. LE LOWER_LIMIT THEN INCOME_RANGE = "BELOW LOWER LIMIT";
 ELSE IF &VARNAME. GE UPPER_LIMIT THEN INCOME_RANGE = "ABOVE UPPER LIMIT";
 ELSE  &VARNAME._RANGE = "WITHIN RANGE";

PROC SQL;
 CREATE TABLE MS.SASPROJECT_O3 AS
 SELECT *
 FROM MS.SASPROJECT_O2
 WHERE INCOME_RANGE = "WITHIN RANGE";
QUIT;
PROC PRINT DATA = MS.SASPROJECT_O3;
 RUN;
%MEND OUTDETECTION;

%OUTDETECTION(DATA=MS.SASPROJECT, VARNAME=MonthlyRevenue);
