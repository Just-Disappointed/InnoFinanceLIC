*Dataset for finance class
clear all

***Data about science
use "C:\Users\tc30\Desktop\Finance Brief\Science Journal.dta", replace


***Fixing names 
replace country = "Russian Federation" if country == "Russia"
replace country = "Congo, Dem. Rep." if country == "Democratic Republic of Congo"
replace country = "Congo, Rep." if country == "Congo"
replace country = "Bahamas, The." if country == "Bahamas"
replace country = "Brunei Darussalam" if country == "Brunei"
replace country = "Cabo Verde" if country == "Cape Verde"
replace country = "Timor-Leste" if country == "East Timor"
replace country = "Egypt, Arab Rep." if country == "Egypt"
replace country = "Gambia, The." if country == "Gambia"
replace country = "Iran, Islamic Rep." if country == "Iran"
replace country = "Kyrgyz Republic" if country == "Kyrgyzstan"
replace country = "Laos PRD" if country == "Laos"
replace country = "Micronesia, Fed. Sts." if country == "Micronesia (country)"
replace country = "West Bank and Gaza" if country == "Palestine"
replace country = "St. Vincent and the Grenadines" if country == "Saint Vincent and the Grenadines"
replace country = "St. Kitts and Nevis" if country == "Saint Kitts and Nevis"
replace country = "St. Lucia" if country == "Saint Lucia"
replace country = "Korea, Rep." if country == "South Korea"
replace country = "Korea, Dem. People's Rep." if country == "North Korea"
replace country = "Syrian Arab Republic" if country == "Syria"
replace country = "Turkiye" if country == "Turkey"
replace country = "Venezuela, RB" if country == "Venezuela"
replace country = "Viet Nam" if country == "Vietnam"
replace country = "Yemen, Rep." if country == "Yemen"
replace country = "Slovak Republic" if country == "Slovakia"



save "C:\Users\tc30\Desktop\Finance Brief\Science Journal.dta", replace
clear all

***Data about GDP
import excel "C:\Users\tc30\Downloads\P_Data_Extract_From_World_Development_Indicators (42).xlsx", sheet("Data") firstrow

ren CountryName country
ren Time year
ren GDPconstant2015US GDP
merge m:1 country year using "C:\Users\tc30\Desktop\Finance Brief\Science Journal.dta"
keep if _merge == 3
drop _merge

save "C:\Users\tc30\Desktop\Finance Brief\Science_GDP.dta", replace
clear all


****controls data
import excel "C:\Users\tc30\Downloads\P_Data_Extract_From_World_Development_Indicators (54).xlsx", sheet("Data") firstrow

ren CountryName country
ren Time year
merge m:1 country year using "C:\Users\tc30\Desktop\Finance Brief\Science_GDP.dta"
keep if _merge == 3
drop _merge

save "C:\Users\tc30\Desktop\Finance Brief\Science_GDP_controls.dta", replace
clear all

***Some more controls 
import excel "C:\Users\tc30\Downloads\P_Data_Extract_From_World_Development_Indicators (55).xlsx", sheet("Data") firstrow
ren CountryName country
ren Time year
merge m:1 country year using "C:\Users\tc30\Desktop\Finance Brief\Science_GDP_controls.dta"
keep if _merge == 3
drop _merge

save "C:\Users\tc30\Desktop\Finance Brief\Science_GDP_control_controls.dta", replace
clear all

****Exchange rate data 
import excel "C:\Users\tc30\Downloads\exCHange.xlsx", sheet("Sheet1") firstrow
ren Year year
ren Country country
keep if Status == "yes"
drop if Category == "Exchange rate anchor"
drop if Category == "U.S. dollar"
drop if Category == "Euro"

gen Cap_Mob = 0
replace Cap_Mob = 1 if inlist(Category,"Floating","Free floating")

merge m:1 country year using "C:\Users\tc30\Desktop\Finance Brief\Science_GDP_control_controls.dta"

keep if _merge == 3
drop _merge
save "C:\Users\tc30\Desktop\Finance Brief\Science_GDP_Exch.dta", replace
clear all




***I forgot the net interest margins 
import excel "C:\Users\tc30\Downloads\P_Data_Extract_From_World_Development_Indicators (34).xlsx", sheet("Data") firstrow
ren CountryName country
ren Time year
ren Interestratespreadlendingra Int_Spread




*****************************************************************
*****************************************************************
*****************************************************************
*prepare data
merge m:m country year using "C:\Users\tc30\Desktop\Finance Brief\Science_GDP_Exch.dta"


keep if _merge == 3
drop _merge
drop if Category == "Other"
drop if Category == "Composite"


egen countrynum = group(country)
tsset countrynum year

*rename and generate some variables
ren Populationtotal pop
ren Personalremittancesreceived remit
ren Foreigndirectinvestmentneti FDI
ren Netofficialdevelopmentassista ODA
ren Unemploymentwithadvancededuca unep_adv
ren Unemploymenttotaloftotal unemp
ren IndividualsusingtheInternet internet
ren Accesstoelectricityofpopu electr
ren Populationages1564oftota pop_1564
ren Ruralpopulationoftotalpop rural_pop
ren Urbanpopulationoftotalpop urban_pop
ren Urbanpopulationgrowthannual urb_growth

*Generate interactions 
gen GDP_X_CapMob = GDP * Cap_Mob
gen GDP_X_friction = GDP * Int_Spread
gen CapMob_X_friction = Cap_Mob * Int_Spread





*******generate lags
***Okay, lets do some lags for the friction GDP interaction

*GDP_X_friction
gen GDP_X_friction_lag1 = GDP_X_friction[_n-1]
gen GDP_X_friction_lag2 = GDP_X_friction[_n-2]
gen GDP_X_friction_lag3 = GDP_X_friction[_n-3]
gen GDP_X_friction_lag4 = GDP_X_friction[_n-4]
gen GDP_X_friction_lag5 = GDP_X_friction[_n-5]

*GDP_X_CapMob
gen GDP_X_CapMob_lag1 = GDP_X_CapMob[_n-1]
gen GDP_X_CapMob_lag2 = GDP_X_CapMob[_n-2]
gen GDP_X_CapMob_lag3 = GDP_X_CapMob[_n-3]
gen GDP_X_CapMob_lag4 = GDP_X_CapMob[_n-4]
gen GDP_X_CapMob_lag5 = GDP_X_CapMob[_n-5]

*CapMob_X_friction
gen CapMob_X_friction_lag1 = CapMob_X_friction[_n-1]
gen CapMob_X_friction_lag2 = CapMob_X_friction[_n-2]
gen CapMob_X_friction_lag3 = CapMob_X_friction[_n-3]
gen CapMob_X_friction_lag4 = CapMob_X_friction[_n-4]
gen CapMob_X_friction_lag5 = CapMob_X_friction[_n-5]

*GDP
gen GDP_lag1 = GDP[_n-1]
gen GDP_lag2 = GDP[_n-2]
gen GDP_lag3 = GDP[_n-3]
gen GDP_lag4 = GDP[_n-4]
gen GDP_lag5 = GDP[_n-5]


*friction
gen friction_lag1 = Int_Spread[_n-1]
gen friction_lag2 = Int_Spread[_n-2]
gen friction_lag3 = Int_Spread[_n-3]
gen friction_lag4 = Int_Spread[_n-4]
gen friction_lag5 = Int_Spread[_n-5]


****************************REGRESSIONS 
*establish preliminary regressions 
reg sciJourn CapMob_X_friction
outreg2 using preliminary.doc, replace

reg sciJourn CapMob_X_friction GDP
outreg2 using preliminary.doc, append

reg sciJourn GDP_X_friction CapMob_X_friction
outreg2 using preliminary.doc, append

reg sciJourn CapMob_X_friction GDP Int_Spread
outreg2 using preliminary.doc, append


***Okay, now the actual analysis 
reg sciJourn GDP
outreg2 using preliminary.doc, replace

reg sciJourn Int_Spread
outreg2 using preliminary.doc, append

reg sciJourn Cap_Mob
outreg2 using preliminary.doc, append

reg sciJourn GDP Int_Spread GDP_X_friction
outreg2 using preliminary.doc, append

reg sciJourn GDP Cap_Mob GDP_X_CapMob
outreg2 using preliminary.doc, append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction
outreg2 using preliminary.doc, append


***Let's do this regression again but with time lags
reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction
outreg2 using Finance_Innovation_lag.doc, replace

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction_lag1 CapMob_X_friction_lag1
outreg2 using Finance_Innovation_lag.doc, append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction_lag2 CapMob_X_friction_lag2
outreg2 using Finance_Innovation_lag.doc, append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction_lag3 CapMob_X_friction_lag3
outreg2 using Finance_Innovation_lag.doc, append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction_lag4 CapMob_X_friction_lag4
outreg2 using Finance_Innovation_lag.doc, append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction_lag5 CapMob_X_friction_lag5
outreg2 using Finance_Innovation_lag.doc, append

***combining lags
reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 i.countrynum
outreg2 using Finance_Innovation_lag_combo.doc, drop(i.countrynum) replace

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 GDP_X_friction_lag2 CapMob_X_friction_lag2 i.countrynum i.year
outreg2 using Finance_Innovation_lag_combo.doc, drop(i.countrynum) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 GDP_X_friction_lag2 CapMob_X_friction_lag2 GDP_X_friction_lag3 CapMob_X_friction_lag3 i.countrynum
outreg2 using Finance_Innovation_lag_combo.doc, drop(i.countrynum) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 GDP_X_friction_lag2 CapMob_X_friction_lag2 GDP_X_friction_lag3 CapMob_X_friction_lag3 GDP_X_friction_lag4 CapMob_X_friction_lag4 i.countrynum
outreg2 using Finance_Innovation_lag_combo.doc, drop(i.countrynum) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 GDP_X_friction_lag2 CapMob_X_friction_lag2 GDP_X_friction_lag3 CapMob_X_friction_lag3 GDP_X_friction_lag4 CapMob_X_friction_lag4 GDP_X_friction_lag5 CapMob_X_friction_lag5 i.countrynum 
outreg2 using Finance_Innovation_lag_combo.doc, drop(i.countrynum) append



reg sciJourn GDP_X_friction

reg sciJourn GDP_X_friction_lag1

reg sciJourn GDP_X_friction GDP_X_friction_lag1






outreg2 using Finance_Innovation.doc, append

reg sciJourn GDP_X_CapMob
reg sciJourn GDP_X_CapMob_lag1


*both
reg sciJourn GDP_X_friction GDP_X_CapMob
reg sciJourn GDP_X_friction_lag1 GDP_X_CapMob_lag1
reg sciJourn GDP_X_friction_lag2 GDP_X_CapMob_lag2
reg sciJourn GDP_X_friction_lag1 GDP_X_CapMob_lag1 GDP_X_friction_lag2 GDP_X_CapMob_lag2

reg sciJourn GDP_X_friction_lag5 GDP_X_CapMob_lag5





***combining lags and controls 
reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 i.countrynum
outreg2 using Finance_Innovation_final.doc, drop(i.countrynum) replace

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 pop unemp i.countrynum
outreg2 using Finance_Innovation_final.doc, drop(i.countrynum) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 pop unemp i.countrynum
outreg2 using Finance_Innovation_final.doc, drop(i.countrynum) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 GDP_X_friction_lag2 CapMob_X_friction_lag2 pop unemp i.countrynum
outreg2 using Finance_Innovation_final.doc, drop(i.countrynum) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 GDP_X_friction_lag2 CapMob_X_friction_lag2 GDP_X_friction_lag3 CapMob_X_friction_lag3 pop unemp i.countrynum
outreg2 using Finance_Innovation_final.doc, drop(i.countrynum) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 GDP_X_friction_lag2 CapMob_X_friction_lag2 GDP_X_friction_lag3 CapMob_X_friction_lag3 GDP_X_friction_lag4 CapMob_X_friction_lag4 pop unemp i.countrynum
outreg2 using Finance_Innovation_final.doc, drop(i.countrynum) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 GDP_X_friction_lag2 CapMob_X_friction_lag2 GDP_X_friction_lag3 CapMob_X_friction_lag3 GDP_X_friction_lag4 CapMob_X_friction_lag4 GDP_X_friction_lag5 CapMob_X_friction_lag5 pop unemp i.countrynum
outreg2 using Finance_Innovation_final.doc, drop(i.countrynum) append


****Explore 2 lags 
reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 i.countrynum
outreg2 using Final_financial.doc, drop(i.countrynum) replace

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 pop unemp i.countrynum
outreg2 using Final_financial.doc, drop(i.countrynum) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 pop unemp i.countrynum i.year
outreg2 using Final_financial.doc, drop(i.countrynum) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 pop unemp i.countrynum i.year
outreg2 using Final_financial.doc, drop(i.countrynum) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction GDP_X_friction_lag1 CapMob_X_friction_lag1 GDP_X_friction_lag2 CapMob_X_friction_lag2 pop unemp i.countrynum i.year 
outreg2 using Final_financial.doc, drop(i.countrynum) append


reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction CapMob_X_friction i.countrynum i.year
outreg2 using Final_financial.doc, drop(i.countrynum i.year pop unemp) replace

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction GDP_X_friction_lag1 CapMob_X_friction CapMob_X_friction_lag1 pop unemp i.countrynum i.year
outreg2 using Final_financial.doc, drop(i.countrynum i.year pop unemp) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction GDP_X_friction_lag1 GDP_X_friction_lag2 CapMob_X_friction CapMob_X_friction_lag1 CapMob_X_friction_lag2 pop unemp i.countrynum i.year
outreg2 using Final_financial.doc, drop(i.countrynum i.year pop unemp) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction GDP_X_friction_lag1 GDP_X_friction_lag2 CapMob_X_friction CapMob_X_friction_lag1 CapMob_X_friction_lag2 pop unemp i.countrynum i.year
outreg2 using Final_financial.doc, drop(i.countrynum i.year pop unemp) append

reg sciJourn GDP Int_Spread Cap_Mob GDP_X_friction GDP_X_friction_lag1 GDP_X_friction_lag2 GDP_X_friction_lag3 CapMob_X_friction CapMob_X_friction_lag1 CapMob_X_friction_lag2 CapMob_X_friction_lag3 pop unemp i.countrynum i.year
outreg2 using Final_financial.doc, drop(i.countrynum i.year pop unemp) append

*****
      Source |       SS           df       MS      Number of obs   =     1,005
-------------+----------------------------------   F(113, 891)     =   4436.46
       Model |  1.6079e+12       113  1.4229e+10   Prob > F        =    0.0000
    Residual |  2.8577e+09       891  3207251.66   R-squared       =    0.9982
-------------+----------------------------------   Adj R-squared   =    0.9980
       Total |  1.6107e+12     1,004  1.6043e+09   Root MSE        =    1790.9

----------------------------------------------------------------------------------------
              sciJourn | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-----------------------+----------------------------------------------------------------
                   GDP |   3.43e-08   4.56e-10    75.15   0.000     3.34e-08    3.52e-08
            Int_Spread |  -27.07693   42.01708    -0.64   0.519    -109.5409    55.38705
               Cap_Mob |    916.949   462.5052     1.98   0.048      9.22238    1824.676
        GDP_X_friction |   3.53e-10   6.56e-11     5.38   0.000     2.25e-10    4.82e-10
     CapMob_X_friction |  -86.54557   50.23506    -1.72   0.085    -185.1384    12.04727
   GDP_X_friction_lag1 |  -8.25e-12   2.29e-11    -0.36   0.719    -5.32e-11    3.67e-11
CapMob_X_friction_lag1 |   52.23501   25.98352     2.01   0.045     1.238985     103.231
                   pop |   .0000499   .0000252     1.98   0.048     5.10e-07    .0000994
                 unemp |   152.3698   50.60108     3.01   0.003     53.05864     251.681

				 
*****
      Source |       SS           df       MS      Number of obs   =     1,005
-------------+----------------------------------   F(123, 881)     =   4096.22
       Model |  1.6079e+12       123  1.3072e+10   Prob > F        =    0.0000
    Residual |  2.8116e+09       881     3191331   R-squared       =    0.9983
-------------+----------------------------------   Adj R-squared   =    0.9980
       Total |  1.6107e+12     1,004  1.6043e+09   Root MSE        =    1786.4

----------------------------------------------------------------------------------------
              sciJourn | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-----------------------+----------------------------------------------------------------
                   GDP |   3.42e-08   4.66e-10    73.33   0.000     3.33e-08    3.51e-08
            Int_Spread |  -31.59103   42.10714    -0.75   0.453     -114.233    51.05098
               Cap_Mob |   943.0786   464.0581     2.03   0.042     32.29024    1853.867
        GDP_X_friction |   3.51e-10   6.61e-11     5.32   0.000     2.22e-10    4.81e-10
     CapMob_X_friction |  -81.68019   50.63416    -1.61   0.107    -181.0579    17.69747
   GDP_X_friction_lag1 |  -7.95e-12   2.30e-11    -0.34   0.730    -5.32e-11    3.73e-11
CapMob_X_friction_lag1 |    49.0804   26.13504     1.88   0.061    -2.213798    100.3746
                   pop |   .0000582   .0000279     2.08   0.038     3.32e-06     .000113
                 unemp |   150.0666   51.36577     2.92   0.004     49.25301    250.8801
