library CMS877HHARMBFHIR version '0.4.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '0.3.009'. The version has been incremented to '0.4.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMCumulativeMedicationDuration version '0.2.000' called CMD // Round 2: in place of hl7.fhir.us.cql.CumulativeMedicationDuration version '2.0.0' (#21)
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include CQMElements version '0.7.000-draft' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.7.000-draft' called CQMInferences // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.7.000-draft' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include MedicationCommon version '0.3.000' called MedicationCommon // Round 2: was version '0.2.000' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "RXNORM": 'http://www.nlm.nih.gov/research/umls/rxnorm'

valueset "Anticoagulants for All Indications": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.22'
valueset "Anemia": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.323'
valueset "Bleeding at Critical Site": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.144'
valueset "Bleeding at Non Critical Site": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.146'
valueset "Blood Transfusion Administration": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.209'
valueset "Cancer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.44'
valueset "Coagulation Disorders": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.23'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Extracorporeal Membrane Oxygenation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.81'
valueset "Hemoglobin lab test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.219'
valueset "Hospital Based Dialysis Services": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.199'
valueset "INR": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.213'
valueset "Liver Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1047.42'
valueset "Not Present On Admission or Documentation Insufficient to Determine": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.198'
valueset "Obstetrics and VTE Obstetrics": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.33'
valueset "Present On Admission Or Clinically Undetermined": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.197'
valueset "Stroke": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.176'
valueset "Apixaban": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.1240.15.2.4005'
valueset "Enoxaparin Anticoagulant": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.268'
valueset "Renal insufficiency": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1330'
valueset "Rivaroxaban Anticoagulant": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.260'
valueset "Fondaparinux Anticoagulant": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.262'
valueset "Dalteparin Anticoagulant": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.263'
valueset "Aspirin and Other Antiplatelets": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.196.12.1211'
valueset "NSAIDs": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1213.9'
valueset "Therapeutic Anticoagulant Medications": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.54'

code "Male (finding)": '248153007' from "SNOMEDCT" display 'Male (finding)'
code "Female (finding)": '248152002' from "SNOMEDCT" display 'Female (finding)'
code "Not applicable (qualifier value)": '473010000' from "SNOMEDCT" display 'Not applicable (qualifier value)'
code "Essential (primary) hypertension": 'I10' from "ICD10CM" display 'Essential (primary) hypertension'
code "Heavy drinker - 7-9u/day (finding)": '160577002' from "SNOMEDCT" display 'Heavy drinker - 7-9u/day (finding)'
code "Very heavy drinker - greater than 9 units/day (finding)": '160578007' from "SNOMEDCT" display 'Very heavy drinker - greater than 9 units/day (finding)'
code "Fairly heavy drinker (finding)": '228278007' from "SNOMEDCT" display 'Fairly heavy drinker (finding)'
code "Very heavy drinker (finding)": '228279004' from "SNOMEDCT" display 'Very heavy drinker (finding)'
code "Heavy drinker (finding)": '86933000' from "SNOMEDCT" display 'Heavy drinker (finding)'
code "Warfarin Sodium 1 MG Oral Tablet": '855288' from "RXNORM" display 'Warfarin Sodium 1 MG Oral Tablet'
code "dabigatran etexilate 150 MG Oral Capsule": '1037045' from "RXNORM" display 'dabigatran etexilate 150 MG Oral Capsule'
code "{74 (apixaban 5 MG Oral Tablet) } Pack": '1992427' from "RXNORM" display '{74 (apixaban 5 MG Oral Tablet) } Pack'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Stratification 1":
  "Denominator" InpatientEncounter
    with "Therapeutic Anticoagulants Medication" Anticoagulants
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that Anticoagulants.effective.toInterval ( ) starts during InpatientEncounter.hospitalization ( )

define "Stratification 2":
  "Denominator" InpatientEncounter
    without "Therapeutic Anticoagulants Medication" Anticoagulants
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that Anticoagulants.effective.toInterval ( ) starts during InpatientEncounter.hospitalization ( )

define "Therapeutic Anticoagulants Medication":
  "Enoxaparin Greater Than 80mg Daily"
    union "Rivaroxaban Greater Than Or Equal To 20 mg Daily"
    union "Fondaparinux Greater Than Or Equal To 5mg Daily"
    union "Dalteparin Greater Than Or Equal To 10,000 IU Daily"
    union "Apixaban Greater Than Or Equal To 10mg Daily"
    union "Always Therapeutic Anticoagulant Medications"
    union "Therapeutic Anticoagulant Medications When Taken Twice A Day"

define "Apixaban Greater Than Or Equal To 10mg Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "Apixaban"] ApixabanMed
    where ApixabanMed.isCompleted ( )
      and ApixabanMed.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and ApixabanMed.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Sum(["USQualityCore.MedicationAdministration": "Apixaban"] SameDayApixaban
          where SameDayApixaban.isCompleted()
            and SameDayApixaban.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and SameDayApixaban.effective.toInterval() starts during EncounterIP.hospitalization()
            and date from start of SameDayApixaban.effective.toInterval() = date from start of ApixabanMed.effective.toInterval()
            and SameDayApixaban.administrationDose() is not null
          return all SameDayApixaban.administrationDose()
      ) >= 10 'mg'
    return ApixabanMed

define "Dalteparin Greater Than Or Equal To 10,000 IU Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "Dalteparin Anticoagulant"] Dalteparin
    where Dalteparin.isCompleted ( )
      and Dalteparin.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and Dalteparin.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Sum(["USQualityCore.MedicationAdministration": "Dalteparin Anticoagulant"] SameDayDalteparin
          where SameDayDalteparin.isCompleted()
            and SameDayDalteparin.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and SameDayDalteparin.effective.toInterval() starts during EncounterIP.hospitalization()
            and SameDayDalteparin.dosage.dose.code.value = '[IU]'
            and date from start of SameDayDalteparin.effective.toInterval() = date from start of Dalteparin.effective.toInterval()
            and SameDayDalteparin.administrationDose() is not null
          return all SameDayDalteparin.administrationDose().value
      ) >= 10000
    return Dalteparin

define "Enoxaparin Greater Than 80mg Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "Enoxaparin Anticoagulant"] Enoxaparin
    where Enoxaparin.isCompleted ( )
      and Enoxaparin.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and Enoxaparin.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Sum(["USQualityCore.MedicationAdministration": "Enoxaparin Anticoagulant"] SameDayEnoxaparin
          where SameDayEnoxaparin.isCompleted()
            and SameDayEnoxaparin.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and SameDayEnoxaparin.effective.toInterval() starts during EncounterIP.hospitalization()
            and date from start of SameDayEnoxaparin.effective.toInterval() = date from start of Enoxaparin.effective.toInterval()
            and SameDayEnoxaparin.administrationDose() is not null
          return all SameDayEnoxaparin.administrationDose()
      ) > 80 'mg'
    return Enoxaparin

define "Fondaparinux Greater Than Or Equal To 5mg Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "Fondaparinux Anticoagulant"] Fondaparinux
    where Fondaparinux.isCompleted ( )
      and Fondaparinux.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and Fondaparinux.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Sum(["USQualityCore.MedicationAdministration": "Fondaparinux Anticoagulant"] SameDayFondaparinux
          where SameDayFondaparinux.isCompleted()
            and SameDayFondaparinux.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and SameDayFondaparinux.effective.toInterval() starts during EncounterIP.hospitalization()
            and date from start of SameDayFondaparinux.effective.toInterval() = date from start of Fondaparinux.effective.toInterval()
            and SameDayFondaparinux.administrationDose() is not null
          return all SameDayFondaparinux.administrationDose()
      ) >= 5 'mg'
    return Fondaparinux

define "Rivaroxaban Greater Than Or Equal To 20 mg Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "Rivaroxaban Anticoagulant"] Rivaroxaban
    where Rivaroxaban.isCompleted ( )
      and Rivaroxaban.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and Rivaroxaban.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Sum(["USQualityCore.MedicationAdministration": "Rivaroxaban Anticoagulant"] SameDayRivaroxaban
          where SameDayRivaroxaban.isCompleted()
            and SameDayRivaroxaban.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and SameDayRivaroxaban.effective.toInterval() starts during EncounterIP.hospitalization()
            and date from start of SameDayRivaroxaban.effective.toInterval() = date from start of Rivaroxaban.effective.toInterval()
            and SameDayRivaroxaban.administrationDose() is not null
          return all SameDayRivaroxaban.administrationDose()
      ) >= 20 'mg'
    return Rivaroxaban

define "Always Therapeutic Anticoagulant Medications":
  ["USQualityCore.MedicationAdministration": "Therapeutic Anticoagulant Medications"] TheraAnticoagMeds
    where TheraAnticoagMeds.isCompleted ( )
      and TheraAnticoagMeds.isInpatient ( )

define "Therapeutic Anticoagulant Medications When Taken Twice A Day":
  "Warfarin Administered At Least Twice Daily"
    union "Dabigatran Administered At Least Twice Daily"
    union "Apixaban Pack Administered At Least Twice Daily"

define "Warfarin Administered At Least Twice Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "Warfarin Sodium 1 MG Oral Tablet"] Warfarin
    where Warfarin.isCompleted ( )
      and Warfarin.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and Warfarin.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Count(["USQualityCore.MedicationAdministration": "Warfarin Sodium 1 MG Oral Tablet"] SameDayWarfarin
          where SameDayWarfarin.isCompleted()
            and SameDayWarfarin.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and SameDayWarfarin.effective.toInterval() starts during EncounterIP.hospitalization()
            and date from start of SameDayWarfarin.effective.toInterval() = date from start of Warfarin.effective.toInterval()
      ) >= 2
    return Warfarin

define "Dabigatran Administered At Least Twice Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "dabigatran etexilate 150 MG Oral Capsule"] Dabigatran
    where Dabigatran.isCompleted ( )
      and Dabigatran.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and Dabigatran.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Count(["USQualityCore.MedicationAdministration": "dabigatran etexilate 150 MG Oral Capsule"] SameDayDabigatran
          where SameDayDabigatran.isCompleted()
            and SameDayDabigatran.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and SameDayDabigatran.effective.toInterval() starts during EncounterIP.hospitalization()
            and date from start of SameDayDabigatran.effective.toInterval() = date from start of Dabigatran.effective.toInterval()
      ) >= 2
    return Dabigatran

define "Apixaban Pack Administered At Least Twice Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "{74 (apixaban 5 MG Oral Tablet) } Pack"] ApixabanPack
    where ApixabanPack.isCompleted ( )
      and ApixabanPack.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and ApixabanPack.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Count(["USQualityCore.MedicationAdministration": "{74 (apixaban 5 MG Oral Tablet) } Pack"] SameDayApixabanPack
          where SameDayApixabanPack.isCompleted()
            and SameDayApixabanPack.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and SameDayApixabanPack.effective.toInterval() starts during EncounterIP.hospitalization()
            and date from start of SameDayApixabanPack.effective.toInterval() = date from start of ApixabanPack.effective.toInterval()
      ) >= 2
    return ApixabanPack

define "Anticoagulant Medication":
  ["USQualityCore.MedicationAdministration": "Anticoagulants for All Indications"] AnticoagMeds
    where AnticoagMeds.isCompleted ( )
      and AnticoagMeds.isInpatient ( )

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Encounter With Anticoagulant Medication And With Obstetrical Condition"
    union "Encounter With Anticoagulant Medication And With Duration Of Less Than 2 Days"
    union "Encounter With Critical Site Or Non Critical Site Bleeding Present On Admission"
    union "Encounter With Dialysis Procedure"
    union "Encounter With Coagulation Disorders"
    union "Encounter With ECMO Procedure"

define "Encounter With A Critical Site Bleeding Diagnosis Which Was Not POA":
  "Denominator" InpatientEncounter
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    let HospPeriod: InpatientEncounter.hospitalization ( )
    where exists ( ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
        where ClaimDiagnosis.isRelatedTo ( InpatientEncounter )
          and ClaimDiagnosis.diagnosis in "Bleeding at Critical Site"
          and ( ClaimDiagnosis.onAdmission in "Not Present On Admission or Documentation Insufficient to Determine"
              or ClaimDiagnosis.onAdmission is null
          )
    )
      and exists ( ["USQualityCore.ConditionProblemsHealthConcerns": "Bleeding at Critical Site"] BleedingDiagnosis
          let BleedingPeriod: BleedingDiagnosis.prevalencePeriod ( )
          where start of BleedingPeriod during HospPeriod
            and exists ( "Anticoagulant Medication" Anticoagulants
                let AnticoagTime: Anticoagulants.effective.toInterval ( )
                where AnticoagTime during HospPeriod
                  and start of AnticoagTime before start of BleedingPeriod
            )
      )

define "Encounter With Anticoagulant Medication":
  "Qualifying Encounter" InpatientHospitalization
    with "Anticoagulant Medication" Anticoagulants
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that Anticoagulants.effective.toInterval ( ) starts during InpatientHospitalization.hospitalization ( )

define "Encounter With Anticoagulant Medication And With Obstetrical Condition":
  "Denominator" InpatientWithMed
    where InpatientWithMed.reasonCode in "Obstetrics and VTE Obstetrics"
      or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Obstetrics and VTE Obstetrics"] D
          where D.encounter.references ( InpatientWithMed )
      )
      or exists ( ClaimElements."Claim Item Diagnosis" C
          where C.isRelatedTo ( InpatientWithMed )
            and C.diagnosis in "Obstetrics and VTE Obstetrics"
      )

define "Encounter With Anticoagulant Medication And With Duration Of Less Than 2 Days":
  "Denominator" EncounterIP
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    where duration in hours of EncounterIP.hospitalization ( ) < 48

define "Encounter With Blood Transfusion Indicative Of Bleeding Event Within 5 Days Of Anticoagulation Medication":
  from
    "Denominator" InpatientEncounter,
    ["USQualityCore.Procedure": "Blood Transfusion Administration"] BloodTransfusion,
    "Anticoagulant Medication" AnticoagulantMedication
    let AnticoagTime: AnticoagulantMedication.effective.toInterval ( ),
    BloodTransTime: BloodTransfusion.performed.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    HospPeriod: InpatientEncounter.hospitalization ( )
    where BloodTransfusion.status = 'completed'
      and BloodTransTime during Interval[start of HospPeriod + 48 hours, end of HospPeriod]
      and BloodTransTime ends 120 hours or less after end of AnticoagTime
      and AnticoagTime during HospPeriod
    return InpatientEncounter

define "Encounter With Coagulation Disorders":
  "Denominator" InpatientWithMed
    where InpatientWithMed.reasonCode in "Coagulation Disorders"
      or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Coagulation Disorders"] D
          where D.encounter.references ( InpatientWithMed )
      )
      or exists ( ClaimElements."Claim Item Diagnosis" C
          where C.isRelatedTo ( InpatientWithMed )
            and C.diagnosis in "Coagulation Disorders"
      )

define "Encounter With Critical Site Or Non Critical Site Bleeding Present On Admission":
  ( "Denominator" InpatientEncounter
      with ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
        such that ClaimDiagnosis.isRelatedTo ( InpatientEncounter )
          and ClaimDiagnosis.onAdmission in "Present On Admission Or Clinically Undetermined"
          and ClaimDiagnosis.diagnosis in "Bleeding at Non Critical Site"
  )
    union ( "Denominator" InpatientEncounter
        with ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
          such that ClaimDiagnosis.isRelatedTo ( InpatientEncounter )
            and ClaimDiagnosis.onAdmission in "Present On Admission Or Clinically Undetermined"
            and ClaimDiagnosis.diagnosis in "Bleeding at Critical Site"
    )

define "Encounter With Dialysis Procedure":
  "Denominator" InpatientEncounter
    with ["USQualityCore.Procedure": "Hospital Based Dialysis Services"] Dialysis
      such that Dialysis.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
        and Dialysis.performed.toInterval ( ) during InpatientEncounter.hospitalization ( )

define "Encounter With ECMO Procedure":
  "Denominator" InpatientEncounter
    with ["USQualityCore.Procedure": "Extracorporeal Membrane Oxygenation"] ECMO
      such that ECMO.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
        and ECMO.performed.toInterval ( ) during InpatientEncounter.hospitalization ( )

define "Encounter With Non Critical Site Bleeding Diagnosis Which Was Not POA":
  "Denominator" InpatientEncounter
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    let HospPeriod: InpatientEncounter.hospitalization ( )
    where exists ( ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
        where ClaimDiagnosis.isRelatedTo ( InpatientEncounter )
          and ClaimDiagnosis.diagnosis in "Bleeding at Non Critical Site"
          and ( ClaimDiagnosis.onAdmission in "Not Present On Admission or Documentation Insufficient to Determine"
              or ClaimDiagnosis.onAdmission is null
          )
    )
      and exists ( ["USQualityCore.ConditionProblemsHealthConcerns": "Bleeding at Non Critical Site"] BleedingDiagnosis
          let BleedingPeriod: BleedingDiagnosis.prevalencePeriod ( )
          where start of BleedingPeriod during HospPeriod
            and exists ( "Anticoagulant Medication" Anticoagulants
                let AnticoagTime: Anticoagulants.effective.toInterval ( )
                where AnticoagTime during HospPeriod
                  and start of AnticoagTime before start of BleedingPeriod
            )
      )

define "Initial Population":
  "Encounter With Anticoagulant Medication"

define "Numerator":
  "Encounter With A Critical Site Bleeding Diagnosis Which Was Not POA"
    union "Encounter With One Bleeding Event Factor With A Non Critical Site Bleeding Diagnosis Which Was Not POA"

define "Qualifying Encounter":
  // Round 2: each inpatient encounter with its ED and observation encounters, from CQMElements, so that hospitalization() can be used in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"(["USQualityCore.Encounter": "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Observation Encounter")) EncounterIP
    where EncounterIP.status = 'finished'
      and EncounterIP.period ends during day of "Measurement Period"
      and Patient.ageInYearsAt ( date from start of EncounterIP.period ) >= 18

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define "Encounter With One Bleeding Event Factor With A Non Critical Site Bleeding Diagnosis Which Was Not POA":
  "Encounter With Non Critical Site Bleeding Diagnosis Which Was Not POA"
    intersect ( "Encounter With Blood Transfusion Indicative Of Bleeding Event Within 5 Days Of Anticoagulation Medication"
        union "Encounter With 3 g dL Decrease In Hemoglobin"
    )

define "Encounter With 3 g dL Decrease In Hemoglobin":
  "Encounter With Decrease Of 3 g dL Between Hemoglobin Lab Tests Done Within 48 Hour Period With Confirmatory Decrease And Within 5 Days Of Anticoagulation Medication"

define "Encounter With Decrease Of 3 g dL Between Hemoglobin Lab Tests Done Within 48 Hour Period With Confirmatory Decrease And Within 5 Days Of Anticoagulation Medication":
  from
    "Denominator" InpatientEncounter,
    "Anticoagulant Medication" AnticoagulantMedication,
    ["USQualityCore.LaboratoryResultObservation": "Hemoglobin lab test"] FirstHemoglobinLabResult,
    ["USQualityCore.LaboratoryResultObservation": "Hemoglobin lab test"] SecondHemoglobinLabResult,
    ["USQualityCore.LaboratoryResultObservation": "Hemoglobin lab test"] SubsequentHemoglobinLabResult
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    let HospPeriod: InpatientEncounter.hospitalization ( ),
    Lab1Result: FirstHemoglobinLabResult.value as Quantity,
    Lab1Time: FirstHemoglobinLabResult.effective.toInterval ( ),
    Lab1TimeGap48h: Interval ( end of Lab1Time, end of Lab1Time + 48 hours],
    Lab2Result: SecondHemoglobinLabResult.value as Quantity,
    Lab2Time: SecondHemoglobinLabResult.effective.toInterval ( ),
    Lab2TimeGap24h: Interval ( end of Lab2Time, end of Lab2Time + 24 hours],
    Lab3Result: SubsequentHemoglobinLabResult.value as Quantity,
    Lab3Time: SubsequentHemoglobinLabResult.effective.toInterval ( ),
    AnticoagTime: AnticoagulantMedication.effective.toInterval ( )
    where FirstHemoglobinLabResult.isResulted ( )
      and SecondHemoglobinLabResult.isResulted ( )
      and SubsequentHemoglobinLabResult.isResulted ( )
      and Lab2Time during Lab1TimeGap48h
      and ( Lab1Result - Lab2Result ) >= 3 'g/dL'
      and FirstHemoglobinLabResult.id != SecondHemoglobinLabResult.id
      and FirstHemoglobinLabResult.id != SubsequentHemoglobinLabResult.id
      and SecondHemoglobinLabResult.id != SubsequentHemoglobinLabResult.id
      and Lab3Time during Lab2TimeGap24h
      and Lab3Result <= Lab2Result
      and AnticoagTime during HospPeriod
      and Lab1Time during HospPeriod
      and Lab2Time during HospPeriod
      and Lab3Time during HospPeriod
      and start of Lab1Time 120 hours or less after end of AnticoagTime
      and start of Lab2Time 120 hours or less after end of AnticoagTime
      and start of Lab3Time 120 hours or less after end of AnticoagTime
      and not exists ( ["USQualityCore.LaboratoryResultObservation": "Hemoglobin lab test"] Confirm24hHemoglobin
          let Confirm24hrTime: Confirm24hHemoglobin.effective.toInterval ( ),
          Confirm24hrResult: Confirm24hHemoglobin.value as Quantity
          where Confirm24hrTime during Lab2TimeGap24h
            and Confirm24hrTime during HospPeriod
            and Confirm24hrResult > Lab3Result
            and Confirm24hHemoglobin.isResulted ( )
      )
    return InpatientEncounter

define "Risk Variable Age 18-29":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 18
      and AgeAtEncounterStart <= 29
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 30-39":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 30
      and AgeAtEncounterStart <= 39
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 40-49":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 40
      and AgeAtEncounterStart <= 49
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 50-59":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 50
      and AgeAtEncounterStart <= 59
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 60-69":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 60
      and AgeAtEncounterStart <= 69
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 70-79":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 70
      and AgeAtEncounterStart <= 79
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 80+":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 80
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Male":
  exists ( "Initial Population" )
    and "SDE Sex" ~ "Male (finding)"

define "Risk Variable Female":
  exists ( "Initial Population" )
    and "SDE Sex" ~ "Female (finding)"

define "Risk Variable Cancer":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Cancer"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Stroke":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Stroke"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Anemia":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Anemia"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Renal Insufficiency":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Renal insufficiency"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Hypertension":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis ~ "Essential (primary) hypertension"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Liver Disease":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Liver Disease"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable INR":
  from
    "Initial Population" EncounterIP,
    ["USQualityCore.LaboratoryResultObservation": "INR"] INRLabTest
    where INRLabTest.isResulted ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and INRLabTest.effective.toInterval ( ) during EncounterIP.hospitalization ( )
      and ( INRLabTest.value as Quantity ) > 3.5
    return all Tuple {
      encounterId: EncounterIP.id,
      labId: INRLabTest.id,
      code: INRLabTest.code,
      result: INRLabTest.value,
      resultTime: INRLabTest.effective
    }

define "Risk Variable Prior Bleeding":
  from
    "Initial Population" EncounterIP,
    ( ["USQualityCore.ConditionProblemsHealthConcerns": "Bleeding at Critical Site"]
      union ["USQualityCore.ConditionProblemsHealthConcerns": "Bleeding at Non Critical Site"] ) PriorBleedingDiagnosis
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    where PriorBleedingDiagnosis.prevalencePeriod ( ) before EncounterIP.hospitalization ( )
      and ( PriorBleedingDiagnosis.verificationStatus is not null implies not PriorBleedingDiagnosis.isRefuted ( ) )
    return Tuple {
      encounterId: EncounterIP.id,
      code: PriorBleedingDiagnosis.code
    }

define "Risk Variable Medication Interactions":
  from
    "Initial Population" EncounterIP,
    ( ["USQualityCore.MedicationRequest": "Aspirin and Other Antiplatelets"]
      union ["USQualityCore.MedicationRequest": "NSAIDs"] ) MedInteraction
    let MedPeriod: MedInteraction.medicationRequestPeriod ( )
    where MedInteraction.isActive ( )
      and MedInteraction.isOrderIntent ( )
      and MedPeriod is not null
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and MedPeriod overlaps EncounterIP.hospitalization ( )
    return Tuple {
      encounterId: EncounterIP.id,
      code: MedInteraction.medication
    }

define "Risk Variable Heavy Alcohol Use":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ( ClaimDiagnosis.diagnosis ~ "Heavy drinker - 7-9u/day (finding)"
          or ClaimDiagnosis.diagnosis ~ "Very heavy drinker - greater than 9 units/day (finding)"
          or ClaimDiagnosis.diagnosis ~ "Fairly heavy drinker (finding)"
          or ClaimDiagnosis.diagnosis ~ "Very heavy drinker (finding)"
          or ClaimDiagnosis.diagnosis ~ "Heavy drinker (finding)"
      )
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable All Encounter Diagnoses With Rank And POA Indication":
  "Initial Population" QualifyingEncounter
    let ClaimDiagnoses: ( ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
        where ClaimDiagnosis.isRelatedTo ( QualifyingEncounter )
    )
    return Tuple {
      encounterId: QualifyingEncounter.id,
      diagnosis: ClaimDiagnoses.diagnosis,
      POA: ClaimDiagnoses.onAdmission
    }

define fluent function administrationDose(theAdministration USQualityCore.MedicationAdministration):
  FHIRHelpers.ToQuantity ( theAdministration.dosage.dose as FHIR.Quantity )

// Round 2: removed the local hospitalizationWithPriorEDAndObservation(), which grouped each inpatient encounter with prior ED and observation encounters on every call; its calls are hospitalization() from CQMElements, on the inpatient encounters grouped once by CQMElements."Inpatient Hospitalization Encounters" (#21, #69)