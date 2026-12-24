library JCCommon version '8.40.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '8.39.000'. The version has been incremented to '8.40.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements

include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include CQMElements version '0.6.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.6.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

valueset "Comfort Measures": 'http://cts.nlm.nih.gov/fhir/ValueSet/1.3.6.1.4.1.33895.1.3.0.45'
valueset "Discharge To Acute Care Facility": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.87'
valueset "Discharged to Health Care Facility for Hospice Care": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.207'
valueset "Discharged to Home for Hospice Care": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.209'
valueset "Ischemic Stroke": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.247'
valueset "Left Against Medical Advice": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.308'
valueset "Nonelective Inpatient Encounter": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.424'
valueset "Patient Expired": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.309'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "NonElective Inpatient Enounter":
  [USQualityCore.Encounter:  "Nonelective Inpatient Encounter"] NonElectiveIPEncounter
    where NonElectiveIPEncounter.status =  'finished'

define "Non Elective Inpatient Encounter With Age":
  (CQMElements."Hospitalization Encounters"(
    CQMElements."Emergency Department Encounter"
      union CQMElements."Observation Encounter"
      union "NonElective Inpatient Enounter"
  )) NonElectiveEncounter
       where NonElectiveEncounter.type in CQMConcepts."Encounter Inpatient"
        and AgeInYearsAt(date from start of NonElectiveEncounter.period ) >= 18
         and NonElectiveEncounter.period ends during day of "Measurement Period"


define "Ischemic Stroke Encounter":
  "Non Elective Inpatient Encounter With Age" NonElectiveEncounterWithAge
      with ClaimElements."Claim Item Diagnosis" PrincipalStroke
      such that PrincipalStroke.isRelatedTo(NonElectiveEncounterWithAge)
        and PrincipalStroke.diagnosis in "Ischemic Stroke"
        and PrincipalStroke.diagnosisType.isPrincipalDiagnosis()
 //   let claimDiagnosis: (ClaimElements."Claim Item Diagnosis" CID where CID.serviced during NonElectiveEncounterWithAge.period)
  //  where exists (claimDiagnosis) CD
  //        where CD.diagnosis in "Ischemic Stroke"
   //         and CD.diagnosisType.isPrincipalDiagnosis()
        

define "Ischemic Stroke Encounters With Selected Discharge Disposition":
  "Ischemic Stroke Encounter" IschemicStrokeEncounter
  let DischDisp: IschemicStrokeEncounter.hospitalization.dischargeDisposition
  	where  DischDisp in "Discharge To Acute Care Facility"
		or DischDisp in "Left Against Medical Advice"
		or DischDisp in "Patient Expired"
		or DischDisp in "Discharged to Home for Hospice Care"
		or DischDisp in "Discharged to Health Care Facility for Hospice Care"			

define "Encounter With Comfort Measures During Hospitalization":
  "Ischemic Stroke Encounter" IschemicStrokeEncounter
    with "Intervention Comfort Measures" ComfortMeasure
     // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
     such that Coalesce(start of ComfortMeasure.performed.toInterval(), ComfortMeasure.authoredOn) during IschemicStrokeEncounter.hospitalization()

define "Intervention Comfort Measures":
  ( ["ServiceRequest": "Comfort Measures"] ComfortCare
    where ComfortCare.status in { 'active', 'completed', 'on-hold' }
      and ComfortCare.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }
  )  
  union ( ["Procedure": "Comfort Measures"] ComfortCarePerformed
        where ComfortCarePerformed.status in { 'completed', 'in-progress' }
  )
  
define fluent function calendarDayOfOrDayAfter(StartValue DateTime):
  Interval [date from (StartValue), date from (StartValue) + 1 day]
  
 define function "Has Selected Discharge Disposition"(encounterdis Encounter):
  encounterdis.hospitalization.dischargeDisposition in "Discharge To Acute Care Facility"
    or encounterdis.hospitalization.dischargeDisposition in "Left Against Medical Advice"
    or encounterdis.hospitalization.dischargeDisposition in "Patient Expired"
    or encounterdis.hospitalization.dischargeDisposition in "Discharged to Home for Hospice Care"
    or encounterdis.hospitalization.dischargeDisposition in "Discharged to Health Care Facility for Hospice Care"
    
// Round 2: parameter typed USQualityCore.Encounter, since hospitalization() from CQMElements takes one in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21)
define fluent function fromDayOfStartOfHospitalizationToDayAfterAdmission(TheEncounter USQualityCore.Encounter):
	Interval[ date from (start of TheEncounter.hospitalization()), date from (start of TheEncounter.period) + 1 days]
	
define fluent function isReasonForVisit(condition FHIR.Condition, encounter USQualityCore.Encounter):
  encounter.reasonReference.references(condition)	
// Round 2: parameter typed USQualityCore.Encounter, since hospitalization() from CQMElements takes one in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21)
define fluent function fromDayOfStartOfHospitalizationToDayAfterAdmission(TheEncounter USQualityCore.Encounter):
	Interval[ date from (start of TheEncounter.hospitalization()), date from (start of TheEncounter.period) + 1 days]