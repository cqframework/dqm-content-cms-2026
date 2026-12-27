library CMS1028FHIRPCSevereOBComps version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.005'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
include PCMaternal version '5.34.000-proposed' called PCMaternal // Round 2: proposed version, was '5.33.000'
include CQMConcepts version '0.7.000-draft' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include CQMElements version '0.7.000-draft' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.7.000-draft' called CQMInferences // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "LOINC": 'http://loinc.org'
codesystem "Present On Admission Indicators": 'https://www.cms.gov/Medicare/Medicare-Fee-for-Service-Payment/HospitalAcqCond/Coding'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "20 to 42 Plus Weeks Gestation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.67'
valueset "Acute Heart Failure": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.233'
valueset "Acute Myocardial Infarction": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.623'
valueset "Acute or Persistent Asthma": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.271'
valueset "Acute Renal Failure": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.53'
valueset "Acute Respiratory Distress Syndrome": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.214'
valueset "Air and Thrombotic Embolism": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.243'
valueset "Amniotic Fluid Embolism": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.217'
valueset "Anemia": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.323'
valueset "Aortic Aneurysm": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.219'
valueset "Autoimmune Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.311'
valueset "Bariatric Surgery": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.317'
valueset "Bleeding Disorder": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.287'
valueset "Blood Transfusion": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.213'
valueset "Cardiac Arrest Ventricular Fibrillation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.221'
valueset "Cardiac Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.341'
valueset "Conversion of Cardiac Rhythm": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.357'
valueset "Creatinine Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.2363'
valueset "Disseminated Intravascular Coagulation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.223'
valueset "Eclampsia": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.225'
valueset "Economic Housing Instability": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.292'
valueset "Federal Administrative Sex": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1021.121'
valueset "Gastrointestinal Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.338'
valueset "Gestational Diabetes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.269'
valueset "Heart Failure Cardiac Arrest Related to Procedure or Surgery": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.227'
valueset "Hematocrit Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.114'
valueset "HIV in Pregnancy Childbirth and Puerperium": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.272'
valueset "Hypertension": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.332'
valueset "Hysterectomy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.358'
valueset "Long Term Anticoagulant Use": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.366'
valueset "Mental Health Disorder": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.314'
valueset "Mild or Moderate Preeclampsia": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.329'
valueset "Morbid or Severe Obesity": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.290'
valueset "Multiple Pregnancy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.284'
valueset "Neuromuscular Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.308'
valueset "Patient Expired": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.309'
valueset "Placental Accreta Spectrum": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.396'
valueset "Placenta Previa": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.78'
valueset "Placental Abruption": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.305'
valueset "Platelet Count Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.127'
valueset "Preexisting Diabetes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.275'
valueset "Present on Admission is No or Unable To Determine": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.370'
valueset "Present On Admission is Yes or Exempt": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.63'
valueset "Preterm Birth": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.299'
valueset "Previous Cesarean": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.278'
valueset "Puerperal Cerebrovascular Disorder": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.229'
valueset "Pulmonary Edema": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.231'
valueset "Pulmonary Hypertension": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.281'
valueset "Renal Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.335'
valueset "Sepsis": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.237'
valueset "Severe Anesthesia Complications": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.235'
valueset "Severe Maternal Morbidity Diagnoses": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.255'
valueset "Severe Maternal Morbidity Procedures": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.256'
valueset "Severe Preeclampsia": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.327'
valueset "Shock": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.239'
valueset "Sickle Cell Disease with Crisis": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.241'
valueset "Substance Abuse": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.320'
valueset "Thyrotoxicosis": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.296'
valueset "Tracheostomy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.359'
valueset "Venous Thromboembolism in Pregnancy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.363'
valueset "Ventilation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.360'
valueset "White Blood Cells Count Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.129'

code "Heart rate": '8867-4' from "LOINC" display 'Heart rate'
code "Systolic blood pressure": '8480-6' from "LOINC" display 'Systolic blood pressure'
code "Fibrinogen": '3255-7' from "LOINC" display 'Fibrinogen'
code "POA-Y": 'Y' from "Present On Admission Indicators"
code "POA-1": '1' from "Present On Admission Indicators"

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  PCMaternal."Delivery Encounter With Age Range"

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define "SDE Delivery Encounter With Severe Obstetric Complication Diagnosis":
  ( "Delivery Encounter With Severe Obstetric Complications"
    except "SOC With Hysterectomy Or Blood Transfusion With Placental Accreta Spectrum Without Additional SOC" ) Encounter
    where Encounter.pOAIsNoOrUTD ( ) in "Severe Maternal Morbidity Diagnoses"

define "SDE Delivery Encounter With Severe Obstetric Complication Procedures":
  ( "Delivery Encounter With Severe Obstetric Complications"
    except "SOC With Hysterectomy Or Blood Transfusion With Placental Accreta Spectrum Without Additional SOC" ) Encounter
    where exists ( [USQualityCore.Procedure: "Severe Maternal Morbidity Procedures"]
      union [USQualityCore.Procedure: "Blood Transfusion"] ) SMMProcedures
      where SMMProcedures.status = 'completed'
        and SMMProcedures.performed.toInterval ( ) starts during Encounter.hospitalizationWithEDOBTriageObservation ( )

//The following definition is commented out due to issue described in MADiE-2467 whose fix is expected November 24.


define "SDE SOC Diagnoses Detail":
  "SDE Delivery Encounter With Severe Obstetric Complication Diagnosis" Encounter
    let complication: Encounter.pOAIsNoOrUTD ( )
    return {
      id: Encounter.id,
      code: Encounter.type,
      complications: complication Complication
        where Complication in "Severe Maternal Morbidity Diagnoses"
        return {
          code: Complication,
          SOCDxCategory: Complication.sOCDxCategory ( )
        }
    }

define "SDE SOC Procedure Detail":
  "SDE Delivery Encounter With Severe Obstetric Complication Procedures" Encounter
    let procedure: Encounter.sOCProcedures ( )
    return {
      id: Encounter.id,
      code: Encounter.type,
      procedures: procedure P
        return {
          code: P,
          SOCProcedureCategory: P.sOCProcedureCategory ( )
        }
    }

define "SDE All Creatinine Lab Tests":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    let AllCreat: ( [USQualityCore.LaboratoryResultObservation: "Creatinine Lab Test"] CreatinineTest
        where CreatinineTest.effective during Interval[start of TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( ) - 1440 minutes, end of TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( )]
          and CreatinineTest.status in { 'final', 'amended', 'corrected' }
          and CreatinineTest.value is not null
        sort by effective.earliest ( )
    )
    return {
      EncounterId: TwentyWeeksPlusEncounter.id,
      AllCreatResult: AllCreat.value,
      Timing: AllCreat.issued
    }

define "SDE All Fibrinogen Lab Tests":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    let AllFibrinogen: ( [USQualityCore.LaboratoryResultObservation: "Fibrinogen"] FibrinogenTest
        where FibrinogenTest.effective during Interval[start of TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( ) - 1440 minutes, end of TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( )]
          and FibrinogenTest.status in { 'final', 'amended', 'corrected' }
          and FibrinogenTest.value is not null
        sort by effective.earliest ( )
    )
    return {
      EncounterId: TwentyWeeksPlusEncounter.id,
      AllFibrinogenResult: AllFibrinogen.value,
      Timing: AllFibrinogen.issued
    }

define "SDE All Platelet Count Lab Tests":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    let AllPlateletCount: ( [USQualityCore.LaboratoryResultObservation: "Platelet Count Lab Test"] PlateletCount
        where PlateletCount.effective during Interval[start of TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( ) - 1440 minutes, end of TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( )]
          and PlateletCount.status in { 'final', 'amended', 'corrected' }
          and PlateletCount.value is not null
        sort by effective.earliest ( )
    )
    return {
      EncounterId: TwentyWeeksPlusEncounter.id,
      AllPlateletCountResult: AllPlateletCount.value,
      Timing: AllPlateletCount.issued
    }

define "Numerator Exclusions 1":
  "SOC With Hysterectomy Or Blood Transfusion With Placental Accreta Spectrum Without Additional SOC"

define "SOC With Hysterectomy Or Blood Transfusion With Placental Accreta Spectrum Without Additional SOC":
  ( "Delivery Encounter With Severe Obstetric Complications" SOCEncounter
      where ( SOCEncounter.reasonCode in "Placental Accreta Spectrum"
          or exists ( [USQualityCore.ConditionEncounterDiagnosis: "Placental Accreta Spectrum"] PASCondition
              where PASCondition.isReasonForVisit ( SOCEncounter )
                or PASCondition.encounter.references ( SOCEncounter )
          )
      )
        and ( exists "Delivery Encounter With Blood Transfusion"
            or exists "Delivery Encounter With Hysterectomy"
        )
  )      
	//The following logic keeps encounter in the numerator if there is an additional SOC besides Blood Transfusion or Hysterectomy
    
    except ( ( "Delivery Encounter With Severe Obstetric Complications" SOCEncounter
          where SOCEncounter.pOAIsNoOrUTD ( ) in "Severe Maternal Morbidity Diagnoses"
      )
        union "Delivery Encounter With Cardiac Conversion, Tracheostomy Or Ventilation Procedures"
        union "Delivery Encounter With Expiration"
    )

define "Delivery Encounter With Severe Obstetric Complications Excluding Blood Transfusions":
  "Delivery Encounter With Severe Obstetric Complications Diagnosis Or Procedure Excluding Blood Transfusion"
    union "Delivery Encounter With Expiration"

define "Numerator 1":
  "Delivery Encounter With Severe Obstetric Complications"

define "Delivery Encounter With Calculated Gestational Age Greater Than Or Equal To 20 Weeks":
  PCMaternal."Delivery Encounter With Age Range" DeliveryEncounter
    where DeliveryEncounter.calculatedGestationalAge ( ) >= 20

define "Delivery Encounter With Estimated Gestational Age Assessment Greater Than Or Equal To 20 Weeks":
  PCMaternal."Delivery Encounter With Age Range" DeliveryEncounter
    where DeliveryEncounter.calculatedGestationalAge ( ) is null
      and ( DeliveryEncounter.lastEstimatedGestationalAge ( ) >= 20 weeks )


//The next definition establishes a variable of CGA (Calculated Gestational Age).  CGA is a supplemental data element to store the calculated gestational age result from the "CalculatedGestationalAge" function.  The data element enables the capturing and saving of the CGA for data analysis post data receipt. Hospitals do not need to submit any additional data to comply with this definition. 


define "SDE Variable Calculated Gestational Age":
  PCMaternal."Variable Calculated Gestational Age"

define "Cardiac Conversion, Tracheostomy Or Ventilation Procedures":
  [USQualityCore.Procedure: "Conversion of Cardiac Rhythm"]
    union [USQualityCore.Procedure: "Tracheostomy"]
    union [USQualityCore.Procedure: "Ventilation"]

define "Delivery Encounter With Cardiac Conversion, Tracheostomy Or Ventilation Procedures":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    with "Cardiac Conversion, Tracheostomy Or Ventilation Procedures" ConvTrachVentProcedures
      such that ConvTrachVentProcedures.status = 'completed'
        and ConvTrachVentProcedures.performed.toInterval ( ) starts during TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( )

define "Denominator":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation"

define "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation":
  "Delivery Encounter With Calculated Gestational Age Greater Than Or Equal To 20 Weeks"
    union "Delivery Encounter With Estimated Gestational Age Assessment Greater Than Or Equal To 20 Weeks"
    union "Delivery Encounter With Gestational Age Greater Than Or Equal To 20 Weeks Based On Coding"

define "Delivery Encounter With Hysterectomy":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    with [USQualityCore.Procedure: "Hysterectomy"] Hysterectomy
      such that Hysterectomy.status = 'completed'
        and Hysterectomy.performed.toInterval ( ) starts during TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( )

define "Delivery Encounter With Expiration":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.hospitalization.dischargeDisposition in "Patient Expired"

define fluent function isReasonForVisit(condition FHIR.Condition, encounter USQualityCore.Encounter):
  encounter.reasonReference.references ( condition )

define "Delivery Encounter With Gestational Age Greater Than Or Equal To 20 Weeks Based On Coding":
  from
    PCMaternal."Delivery Encounter With Age Range" DeliveryEncounter
    let CGA: DeliveryEncounter.calculatedGestationalAge ( ),
    EGA: DeliveryEncounter.lastEstimatedGestationalAge ( )
    where CGA is null
      and EGA is null
      and ( DeliveryEncounter.reasonCode in "20 to 42 Plus Weeks Gestation"
          or exists ( [USQualityCore.ConditionEncounterDiagnosis: "20 to 42 Plus Weeks Gestation"] GestationDiagnosis
              where GestationDiagnosis.isReasonForVisit ( DeliveryEncounter )
                or GestationDiagnosis.encounter.references ( DeliveryEncounter )
          )
      )
    return DeliveryEncounter

define "Delivery Encounter With Severe Obstetric Complications":
  "Delivery Encounter With Severe Obstetric Complications Diagnosis Or Procedure Excluding Blood Transfusion"
    union "Delivery Encounter With Expiration"
    union "Delivery Encounter With Blood Transfusion"

define "Delivery Encounter With Severe Obstetric Complications Diagnosis Or Procedure Excluding Blood Transfusion":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsNoOrUTD ( ) in "Severe Maternal Morbidity Diagnoses"
      or exists ( [USQualityCore.Procedure: "Severe Maternal Morbidity Procedures"] SMMProcedures
          where SMMProcedures.status = 'completed'
            and SMMProcedures.performed.toInterval ( ) starts during TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( )
      )

define "Numerator 2":
  "Delivery Encounter With Severe Obstetric Complications Excluding Blood Transfusions Only"

define "Delivery Encounter With Severe Obstetric Complications Excluding Blood Transfusions Only":
  "Delivery Encounter With Severe Obstetric Complications"
    intersect "Delivery Encounter With Severe Obstetric Complications Excluding Blood Transfusions"

define "Numerator Exclusions 2":
  "SOC Excluding Blood Transfusions Only With Hysterectomy Or Blood Transfusion With Placental Accreta Spectrum Without Additional SOC"

define "SOC Excluding Blood Transfusions Only With Hysterectomy Or Blood Transfusion With Placental Accreta Spectrum Without Additional SOC":
  ( "Delivery Encounter With Severe Obstetric Complications Excluding Blood Transfusions Only" SOCExcludingTransfusion
      where ( SOCExcludingTransfusion.reasonCode in "Placental Accreta Spectrum"
          or exists ( [USQualityCore.ConditionEncounterDiagnosis: "Placental Accreta Spectrum"] PlacentalSpectrumCondition
              where PlacentalSpectrumCondition.isReasonForVisit ( SOCExcludingTransfusion )
                or PlacentalSpectrumCondition.encounter.references ( SOCExcludingTransfusion )
          )
      )
        and ( exists "Delivery Encounter With Blood Transfusion"
            or exists "Delivery Encounter With Hysterectomy"
        )
  )
	//The following logic keeps encounter in the numerator if there is an additional SOC besides Blood Transfusion or Hysterectomy
    
    except ( ( "Delivery Encounter With Severe Obstetric Complications Excluding Blood Transfusions Only" SOCExcludingTransfusion
          where SOCExcludingTransfusion.pOAIsNoOrUTD ( ) in "Severe Maternal Morbidity Diagnoses"
      )
        union "Delivery Encounter With Cardiac Conversion, Tracheostomy Or Ventilation Procedures"
        union "Delivery Encounter With Expiration"
    )

define "Risk Variable Anemia":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Anemia"

define "Risk Variable Asthma":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Acute or Persistent Asthma"

define "Risk Variable Autoimmune Disease":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Autoimmune Disease"

define "Risk Variable Bariatric Surgery":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Bariatric Surgery"

define "Risk Variable Bleeding Disorder":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Bleeding Disorder"

define "Risk Variable Cardiac Disease":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Cardiac Disease"

define "Risk Variable Economic Housing Instability":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Economic Housing Instability"

define "Risk Variable Gastrointestinal Disease":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Gastrointestinal Disease"

define "Risk Variable Gestational Diabetes":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Gestational Diabetes"

define "Risk Variable HIV":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "HIV in Pregnancy Childbirth and Puerperium"

define "Risk Variable Hypertension":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Hypertension"

define "Risk Variable Long Term Anticoagulant Use":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Long Term Anticoagulant Use"

define "Risk Variable Maternal Age":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    let MaternalAge: Patient.ageInYearsAt ( date from start of TwentyWeeksPlusEncounter.period )
    return { TwentyWeeksPlusEncounter, MaternalAge }

define "Risk Variable Mental Health Disorder":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Mental Health Disorder"

define "Risk Variable Morbid Obesity":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Morbid or Severe Obesity"

define "Risk Variable Multiple Pregnancy":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Multiple Pregnancy"

define "Risk Variable Neuromuscular Disease":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Neuromuscular Disease"

define "Risk Variable Obstetrical VTE":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Venous Thromboembolism in Pregnancy"

define "Risk Variable Other Preeclampsia":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Mild or Moderate Preeclampsia"

define "Risk Variable Placenta Previa":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Placenta Previa"

define "Risk Variable Placental Abruption":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Placental Abruption"

define "Risk Variable Placental Accreta Spectrum":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Placental Accreta Spectrum"

define "Risk Variable Preexisting Diabetes":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Preexisting Diabetes"

define "Risk Variable Previous Cesarean":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Previous Cesarean"

define "Risk Variable Pulmonary Hypertension":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Pulmonary Hypertension"

define "Risk Variable Renal Disease":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Renal Disease"

define "Risk Variable Severe Preeclampsia":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Severe Preeclampsia"

define "Risk Variable Substance Abuse":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Substance Abuse"

define "Risk Variable Thyrotoxicosis":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    where TwentyWeeksPlusEncounter.pOAIsYesOrExempt ( ) in "Thyrotoxicosis"

define "Risk Variable Preterm Birth":
  ( PCMaternal."Delivery Encounter With Age Range" DeliveryEncounter
      let CGA: DeliveryEncounter.calculatedGestationalAge ( ),
      EGA: DeliveryEncounter.lastEstimatedGestationalAge ( )
      where CGA in Interval[20, 36]
        or ( CGA is null
            and ( EGA >= 20 weeks
                and EGA <= 36 weeks
            )
        )
  )
    union ( PCMaternal."Delivery Encounter With Age Range" DeliveryEncounter
        let CGA: DeliveryEncounter.calculatedGestationalAge ( ),
        EGA: DeliveryEncounter.lastEstimatedGestationalAge ( )
        where CGA is null
          and EGA is null
          and DeliveryEncounter.pOAIsYesOrExempt ( ) in "Preterm Birth"
    )

define "Delivery Encounter With Blood Transfusion":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    with [USQualityCore.Procedure: "Blood Transfusion"] BloodTransfusion
      such that BloodTransfusion.status = 'completed'
        and BloodTransfusion.performed.toInterval ( ) starts during TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( )


 //First resulted value 24 hours prior to start of encounter and before time of delivery
 //Report hematocrit as %



define "Risk Variable First Hematocrit Lab Test":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    let FirstHematocrit: First([USQualityCore.LaboratoryResultObservation: "Hematocrit Lab Test"] Hematocrit
        where Hematocrit.issued during Interval[start of TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation() - 1440 minutes, TwentyWeeksPlusEncounter.lastTimeOfDelivery()]
          and Hematocrit.status in { 'final', 'amended', 'corrected' }
          and Hematocrit.value is not null
        sort by effective.earliest()
    )
    return {
      EncounterId: TwentyWeeksPlusEncounter.id,
      FirstHematocritResult: FirstHematocrit.value as Quantity,
      Timing: FirstHematocrit.issued
    }


 //First resulted value 24 hours prior to start of encounter and before time of delivery
 //Report white blood cell count as 10*3/uL



define "Risk Variable First White Blood Cell Count Lab Test":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    let FirstWBC: First([USQualityCore.LaboratoryResultObservation: "White Blood Cells Count Lab Test"] WBC
        where WBC.effective during Interval[start of TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation() - 1440 minutes, TwentyWeeksPlusEncounter.lastTimeOfDelivery()]
          and WBC.status in { 'final', 'amended', 'corrected' }
          and WBC.value is not null
        sort by effective.earliest()
    )
    return {
      EncounterId: TwentyWeeksPlusEncounter.id,
      FirstWBCResult: FirstWBC.value as Quantity,
      Timing: FirstWBC.issued
    }


 //First resulted value 24 hours prior to start of encounter and before time of delivery
 //Report heart rate as beats/min



define "Risk Variable Heart Rate":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    let FirstHeartRate: First([USCore.HeartRateProfile] HeartRate
        where HeartRate.effective.earliest() during Interval[start of TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation() - 1440 minutes, TwentyWeeksPlusEncounter.lastTimeOfDelivery()]
          and HeartRate.status in { 'final', 'amended', 'corrected' }
        sort by effective.earliest()
    )
    return {
      EncounterId: TwentyWeeksPlusEncounter.id,
      FirstHRResult: FirstHeartRate.value as Quantity,
      Timing: FirstHeartRate.effective.earliest ( )
    }
      
      
//First resulted value 24 hours prior to start of encounter and before time of delivery
//Report systolic blood pressure as mm[Hg]



define "Risk Variable Systolic Blood Pressure":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    let FirstSystolicBP: First(["USCore.BloodPressureProfile"] BP
        where BP.effective.earliest() during Interval[start of TwentyWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation() - 1440 minutes, TwentyWeeksPlusEncounter.lastTimeOfDelivery()]
          and BP.status in { 'final', 'amended', 'corrected' }
          and BP.component.value is not null
        sort by effective.earliest()
    )
    return {
      EncounterId: TwentyWeeksPlusEncounter.id,
      FirstSBPResult: singleton from ( FirstSystolicBP.component C
          where C.code ~ "Systolic blood pressure"
          return C.value as Quantity
      ),
      Timing: FirstSystolicBP.effective.earliest ( )
    }

define "SDE All Encounter Diagnoses With POA Indication":
  "Delivery Encounter At Greater Than Or Equal To 20 Weeks Gestation" TwentyWeeksPlusEncounter
    let ClaimEncDx: ( ( ClaimElements."Claim Item Diagnosis" ) CID
        where CID.isRelatedTo ( TwentyWeeksPlusEncounter )
    )
    return {
      id: TwentyWeeksPlusEncounter.id,
      code: TwentyWeeksPlusEncounter.type,
      ClaimEncDxs: ClaimEncDx C
        return {
          code: C.diagnosis,
          sPOA: C.onAdmission
        }
    }

define fluent function pOAIsNoOrUTD(TheEncounter USQualityCore.Encounter):
  ( ClaimElements."Claim Item Diagnosis" ) CID
    where CID.isRelatedTo ( TheEncounter )
      and ( CID.onAdmission in "Present on Admission is No or Unable To Determine"
          or CID.onAdmission is null
      )
    return CID.diagnosis

define fluent function pOAIsYesOrExempt(TheEncounter USQualityCore.Encounter):
  ( ClaimElements."Claim Item Diagnosis" ) CID
    where CID.isRelatedTo ( TheEncounter )
      and ( CID.onAdmission in "Present On Admission is Yes or Exempt" )
    return CID.diagnosis

//  The following fluent function is commented out due to issue described in MADiE-2467 whose fix is expected November 24. 


define fluent function sOCDxCategory(Dx Concept):
  case
    when Dx in "Acute Heart Failure" then 'Acute Heart Failure'
    when Dx in "Acute Myocardial Infarction" then 'Acute Myocardial Infarction'
    when Dx in "Acute Renal Failure" then 'Acute Renal Failure'
    when Dx in "Acute Respiratory Distress Syndrome" then 'Acute Respiratory Distress Syndrome'
    when Dx in "Air and Thrombotic Embolism" then 'Air and Thrombotic Embolism'
    when Dx in "Amniotic Fluid Embolism" then 'Amniotic Fluid Embolism'
    when Dx in "Aortic Aneurysm" then 'Aortic Aneurysm'
    when Dx in "Cardiac Arrest Ventricular Fibrillation" then 'Cardiac Arrest Ventricular Fibrillation'
    when Dx in "Disseminated Intravascular Coagulation" then 'Disseminated Intravascular Coagulation'
    when Dx in "Eclampsia" then 'Eclampsia'
    when Dx in "Heart Failure Cardiac Arrest Related to Procedure or Surgery" then 'Heart Failure Cardiac Arrest Related to Procedure or Surgery'
    when Dx in "Puerperal Cerebrovascular Disorder" then 'Puerperal Cerebrovascular Disorder'
    when Dx in "Pulmonary Edema" then 'Pulmonary Edema'
    when Dx in "Sepsis" then 'Sepsis'
    when Dx in "Severe Anesthesia Complications" then 'Severe Anesthesia Complications'
    when Dx in "Shock" then 'Shock'
    when Dx in "Sickle Cell Disease with Crisis" then 'Sickle Cell Disease with Crisis' 
    else null end

define fluent function sOCProcedureCategory(TheProcedure USQualityCore.Procedure):
  case
    when TheProcedure.code in "Blood Transfusion" then 'Blood Transfusion'
    when TheProcedure.code in "Conversion of Cardiac Rhythm" then 'Conversion of cardiac rhythm'
    when TheProcedure.code in "Hysterectomy" then 'Hysterectomy'
    when TheProcedure.code in "Tracheostomy" then 'Tracheostomy'
    when TheProcedure.code in "Ventilation" then 'Ventilation' 
    else null end

define fluent function sOCProcedures(TheEncounter USQualityCore.Encounter):
  ( [USQualityCore.Procedure: "Severe Maternal Morbidity Procedures"]
    union [USQualityCore.Procedure: "Blood Transfusion"] ) SMMProcedures
    where SMMProcedures.status = 'completed'
      and SMMProcedures.performed.toInterval ( ) starts during TheEncounter.hospitalizationWithEDOBTriageObservation ( )