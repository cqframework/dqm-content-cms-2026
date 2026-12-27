library PCMaternal version '5.34.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '5.33.000'. The version has been incremented to '5.34.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include CQMConcepts version '0.7.000-draft' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include CQMElements version '0.7.000-draft' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.7.000-draft' called CQMInferences // Round 2: was version '0.5.000' (#21)

codesystem "LOINC": 'http://loinc.org' 

valueset "Delivery Procedures": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.59' 
valueset "ED Visit and OB Triage": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.369'
// Round 2: removed valueset "Encounter Inpatient", no longer used: the inpatient encounters come from CQMInferences
valueset "Estimated Gestational Age at Delivery": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.26'
// Round 2: removed valueset "Observation Services", no longer used: the observation encounters come from CQMElements

code "Date and time of obstetric delivery": '93857-1' from "LOINC" display 'Date and time of obstetric delivery'
code "Delivery date Estimated": '11778-8' from "LOINC" display 'Delivery date Estimated'

parameter "Measurement Period" Interval<DateTime>

context Patient

// Round 2: the hospitalization logic drafted here (commented out, "testing issue when using the following definitions and functions") is enabled, using CQMElements."Inpatient Hospitalization Encounters" in place of "Hospitalization Encounters" with a filter on the type of the last encounter in each chain
define "Emergency and OB Triage Encounter":
  [USQualityCore.Encounter:  "ED Visit and OB Triage"] EDOBTriage
    where EDOBTriage.status =  'finished'

// Round 2: each inpatient encounter with its ED, OB triage and observation encounters, from CQMElements
define "Hospitalization Encounter with OB Triage":
  (CQMElements."Inpatient Hospitalization Encounters"(
    CQMInferences."Inpatient Encounter During Measurement Period",
    "Emergency and OB Triage Encounter"
      union CQMElements."Observation Encounter"
  ))

// Round 2: hospitalization() from CQMElements, on the encounters from "Hospitalization Encounter with OB Triage", in place of linking at most one observation visit and one ED or OB triage visit, each ending in the hour before the next encounter starts, from raw retrieves
define fluent function hospitalizationWithEDOBTriageObservation (TheEncounter USQualityCore.Encounter ):
 /*hospitalizationWithEDOBTriageObservation returns the total interval from the start of any immediately prior emergency department, OB Triage or observation visits to the discharge of the given encounter*/
  TheEncounter.hospitalization()

define "Encounter With Age Range":
 // Round 2: from "Hospitalization Encounter with OB Triage", in place of CQMInferences."Inpatient Encounter During Measurement Period", so that hospitalizationWithEDOBTriageObservation() has the linked encounters
 "Hospitalization Encounter with OB Triage" InpatientEncounter
                      where AgeInYearsAt(date from start of InpatientEncounter.period) in Interval[ 8, 65 )

define "Delivery Encounter With Age Range":
  "Encounter With Age Range" EncounterWithAge
   with [USQualityCore.Procedure: "Delivery Procedures"] DeliveryProcedure
  such that DeliveryProcedure.status = 'completed'
        and DeliveryProcedure.performed.toInterval  ( ) starts during EncounterWithAge.hospitalizationWithEDOBTriageObservation ()

define "Variable Calculated Gestational Age":
 "Delivery Encounter With Age Range" DeliveryEncounter
    let CGA: DeliveryEncounter.calculatedGestationalAge()
    return {
      EncounterID: DeliveryEncounter.id,
      CalculatedCGA: CGA
    }

define fluent function calculatedGestationalAge (TheEncounter USQualityCore.Encounter ):
  //Gestational Age = (280 -(Estimated Delivery Date minus Reference Date/Delivery Date))/7
 ( 280 - ( difference in days between TheEncounter.lastTimeOfDelivery () and TheEncounter.lastEstimatedDeliveryDate( )) ) div 7
  

define fluent function lastEstimatedDeliveryDate (TheEncounter USQualityCore.Encounter ):
  //This function identifies the last time the EDD was assessed 42 weeks or less prior to or on delivery and stores the result of that assessment.//
  Last([USQualityCore.SimpleObservation: "Delivery date Estimated"] EstimatedDateOfDelivery
      where EstimatedDateOfDelivery.value as FHIR.dateTime is not null
        and EstimatedDateOfDelivery.status in { 'final', 'amended', 'corrected' }
        and EstimatedDateOfDelivery.effective.earliest ( ) 42 weeks or less before or on TheEncounter.lastTimeOfDelivery ()
      sort by effective.earliest ( )
  ).value as FHIR.dateTime


  define fluent function lastEstimatedGestationalAge (TheEncounter USQualityCore.Encounter ):
  Last([USQualityCore.SimpleObservation: "Estimated Gestational Age at Delivery"] EstimatedGestationalAge
  let EGATiming:  EstimatedGestationalAge.effective.earliest() where 
  (EGATiming 24 hours or less before or on TheEncounter.lastTimeOfDelivery () 
  and EstimatedGestationalAge.value is not null 
  and EstimatedGestationalAge.status in { 'final', 'amended', 'corrected' }) or 
      (EGATiming same day as TheEncounter.lastTimeOfDelivery () 
      and EGATiming during TheEncounter.hospitalizationWithEDOBTriageObservation() 
      and EstimatedGestationalAge.value is not null)
 sort by effective.earliest ())
         .value as Quantity

define fluent function lastTimeOfDelivery (TheEncounter USQualityCore.Encounter ):
  Last([USQualityCore.SimpleObservation: "Date and time of obstetric delivery"] TimeOfDelivery
      where TimeOfDelivery.value as FHIR.dateTime is not null
        and TimeOfDelivery.status in { 'final', 'amended', 'corrected' }
        and TimeOfDelivery.effective.earliest () during TheEncounter.hospitalizationWithEDOBTriageObservation ()
        and TimeOfDelivery.value as FHIR.dateTime during TheEncounter.hospitalizationWithEDOBTriageObservation()
      sort by effective.earliest()
  ).value as FHIR.dateTime