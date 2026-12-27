/*
Draft CQL representation of Hospital Onset Bacteremia and Fungemia Surveillance Measure

This is a direct copy of NHSNHOB with one difference, it uses the HOBOrganismTaxonomySupplement library

This measure is in development, the draft is available in MADiE:
https://madie.cms.gov/measures/6aebe4b2d1505ab04b034482/edit/details/
*/
library HOBSupplement version '0.1.000-draft'

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon

include CQMConcepts version '0.7.000-draft' called CQMConcepts
include CQMElements version '0.7.000-draft' called CQMElements
include HOBOrganismTaxonomySupplement version '0.4.000-draft' called HOBOrganismTaxonomy

valueset "Bacterial Skin Commensals": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.24.7.281' // version '20240918' is released
valueset "Blood Culture Tests for Bacteremia and Fungemia Reporting": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.24.7.1231' // version '20261205', confirmed released
valueset "Specimen Type Blood (Blood Culture)" : 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.24.7.1352' // version '20261209'

parameter "Measurement Period" Interval<DateTime> 

context Patient

define "Bacterial and Fungal Blood Culture Test Results":
  [USQualityCore.LaboratoryResultObservation: "Blood Culture Tests for Bacteremia and Fungemia Reporting"] O
    where O.isResulted()

define "Blood Specimen":
  [USCore.SpecimenProfile: "Specimen Type Blood (Blood Culture)"] S
    where S.status = 'available'

define "Bacteremia or Fungemia Result":
  "Bacterial and Fungal Blood Culture Test Results" R
    where exists (
        HOBOrganismTaxonomy."Bacteria and Fungi - HOB Specific" Organism
          where Organism ~ (R.value as CodeableConcept)
      )
      and not ((R.value as CodeableConcept) in "Bacterial Skin Commensals")

define "Bacteremia or Fungemia Result With Specimen":
  "Bacteremia or Fungemia Result" R
    let specimen: singleton from ("Blood Specimen" S where R.specimen.references(S))
    return {
      result: R,
      specimen: specimen
    }

/*
@description: Returns the specimen collection time if available, falling back to the effective time
@comment: Note that specimen collection time is not a USCI+Qualtiy or USCDI element
*/
define fluent function collectionTime(
  resultWithSpecimen Tuple { 
    result USQualityCore.LaboratoryResultObservation, 
    specimen USCore.SpecimenProfile
  }
):
  Coalesce(
    resultWithSpecimen.specimen.collection.collected.toInterval(), 
    resultWithSpecimen.result.effective.toInterval()
  )

/*
@description: Returns the results in the same blood culture set as the given result: every
result from the same blood specimen. When either result has no specimen, results with the same
collection time are taken to be from the same set.
@comment: A shared specimen is preferred to a shared collection time, because separate sets
(from different sites) are often drawn at the same time.
*/
define fluent function cultureSet(
  resultWithSpecimen Tuple {
    result USQualityCore.LaboratoryResultObservation,
    specimen USCore.SpecimenProfile
  }
):
  "Bacteremia or Fungemia Result With Specimen" RS
    where RS.result.id = resultWithSpecimen.result.id
      or RS.specimen.id = resultWithSpecimen.specimen.id
      or (
        (RS.specimen is null or resultWithSpecimen.specimen is null)
          and start of RS.collectionTime() same as start of resultWithSpecimen.collectionTime()
      )

define "Hospital Stays":
  CQMElements."Hospitalization Encounters"(
    CQMElements."Inpatient Encounter"
      union CQMElements."Emergency Department Encounter"
      union CQMElements."Observation Encounter"
  )

define "Inpatient Encounter":
  "Hospital Stays" Stay
    where Stay.type in CQMConcepts."Encounter Inpatient"

define "Outpatient Encounter":
  "Hospital Stays"
    except "Inpatient Encounter"

/*
An O-COB event occurs when a patient has a bacterial or fungal organism identified 
from a blood culture performed on a blood specimen collected during an ED/Observation-only 
Hospital Stay that does not include an inpatient admission.
*/
define "O-COB Event":
  "Outpatient Encounter" E
    let results: (
      "Bacteremia or Fungemia Result With Specimen" RS 
        where RS.collectionTime() during E.hospitalization()
    )
    where exists (results)
    return {
      encounter: E,
      indexDate: Min(results R return start of R.collectionTime()),
      organisms: results R return R.result.value as CodeableConcept
    }

/*
@description: Returns the community onset window, hospital days 1 to 3
*/
define fluent function communityOnsetWindow(encounter USQualityCore.Encounter):
  encounter.hospitalization().hospitalDays(1, 3)

/*
A COB event occurs when a patient has a bacterial or fungal organism identified from a blood 
culture performed on a blood specimen collected on Hospital Stay days 1 through 3 of a Hospital 
Stay that includes an inpatient admission.
*/
define "COB Event":
  "Inpatient Encounter" E
    let results: (
      "Bacteremia or Fungemia Result With Specimen" RS
        where RS.collectionTime() during E.communityOnsetWindow()
    )
    where exists (results)
    return {
      encounter: E,
      indexDate: Min(results R return start of R.collectionTime()),
      organisms: results R return R.result.value as CodeableConcept
    }

/*
@description: Returns the hospital onset window, hospital day 4 to the end of the hospitalization
*/
define fluent function hospitalOnsetWindow(encounter USQualityCore.Encounter):
  encounter.hospitalization().hospitalDays(4, null)
  
/*
An HOB event occurs when a patient has a bacterial or fungal organism identified from a blood
culture performed on a blood specimen collected on Hospital Stay day 4 or later of a Hospital 
Stay that includes an inpatient admission.

Previous matching COB: if at least one organism in a blood culture set matches an organism from
the COB event of the same Hospital Stay, the entire set is excluded from HOB event determination.
A blood culture set is the results from one blood specimen (its aerobic and anaerobic bottles,
one accession number); without a specimen, the results with the same collection time.
*/
define "HOB Event":
  "Inpatient Encounter" E
    let
      COB: singleton from ("COB Event" COBEvent where E.id = COBEvent.encounter.id),
      results: (
        "Bacteremia or Fungemia Result With Specimen" RS
          where RS.collectionTime() during E.hospitalOnsetWindow()
            and not exists (
              (RS.cultureSet()) SetResult
                where exists (
                  COB.organisms O
                    where O.organismMatches(SetResult.result.value as CodeableConcept)
                )
            )
    )
    where exists (results)
    return {
      encounter: E,
      indexDate: Min(results R return start of R.collectionTime()),
      organisms: results R return R.result.value as CodeableConcept
    }

/*
Metric: O-COB Prevalence Rate
Scoring: Proportion
Initial Population: All encounters for patients of any age in an ED/Observation-only 
Hospital Stay during the measurement period that does not include an inpatient admission.
Numerator: Number of outpatient O-COB events occurring within the measurement period
Denominator: Number ED/OBS-only Hospital Stays occurring within the measurement period
*/

define "Outpatient Encounter During Measurement Period":
  "Outpatient Encounter" O
    where O.hospitalization() overlaps "Measurement Period"

define "O-COB Prevalence Rate Initial Population":
  "Outpatient Encounter During Measurement Period"

define "O-COB Prevalence Rate Denominator":
  "Outpatient Encounter During Measurement Period"

define "O-COB Prevalence Rate Numerator":
  "O-COB Event" OCOBEvent
    where OCOBEvent.indexDate during "Measurement Period"
    return OCOBEvent.encounter

/*
Metric: COB Prevalence Rate
Scoring: Proportion
Initial Population: Patients on Hospital Stay days 1 – 3 during the measurement period whose Hospital Stay includes an inpatient admission
Numerator: Number of COB events occurring within the measurement period
Denominator: Number of Hospital stays that include an inpatient admission where at least one of Hospital Stay days 1-3 falls within the measurement period 
*/

define "Community Eligible Inpatient Encounter During Measurement Period":
  "Inpatient Encounter" I
    where I.communityOnsetWindow() overlaps "Measurement Period"

define "COB Prevalence Rate Initial Population":
  "Community Eligible Inpatient Encounter During Measurement Period"

define "COB Prevalence Rate Denominator":
  "Community Eligible Inpatient Encounter During Measurement Period"

define "COB Prevalence Rate Numerator":
  "COB Event" COBEvent
    where COBEvent.indexDate during "Measurement Period"
    return COBEvent.encounter

/*
Metric: HOB Crude Risk
Scoring: Proportion
Initial Population: Patients on Hospital Stay day 4 or later during the measurement period whose Hospital Stay includes an inpatient admission.
Numerator: Number of Hospital Stays with an HOB event occurring within the measurement period
Denominator: Number of Hospital Stays that include an inpatient admission where Hospital Stay day 4 or later falls within the measurement period
The denominator for HOB crude risk includes Hospital stays eligible for an HOB event during measurement period:
* If an event occurs, the Hospital Stay will not be included in the denominator of subsequent measurement periods. 
*/

define "Hospital Eligible Inpatient Encounter During Measurement Period":
  "Inpatient Encounter" I
    where I.hospitalOnsetWindow() overlaps "Measurement Period"
      and not exists (
        "HOB Event" HOBEvent
          where HOBEvent.encounter.id = I.id
            and HOBEvent.indexDate before start of "Measurement Period"
      )

define "HOB Crude Risk Initial Population":
  "Hospital Eligible Inpatient Encounter During Measurement Period"

define "HOB Crude Risk Denominator":
  "Hospital Eligible Inpatient Encounter During Measurement Period"

define "HOB Crude Risk Numerator":
  "HOB Event" HOBEvent
    where HOBEvent.indexDate during "Measurement Period"
    return HOBEvent.encounter

/*
Metric: HOB Incidence Density
Scoring: Ratio /100.d
Numerator: Number of HOB events
Denominator: Number of Hospital Stay days eligible for a hospital-onset event during the measurement period
Notes: Eligible Hospital Stay days are defined as:
* Hospital Stay day 4 through discharge or index HOB event date.
The denominator observation counts those days as calendar hospital days, including both the first
and the last, limited to the measurement period.
*/

define "HOB Incidence Density Initial Population":
  "Hospital Eligible Inpatient Encounter During Measurement Period"

define "HOB Incidence Density Denominator":
  "Hospital Eligible Inpatient Encounter During Measurement Period"

define function "HOB Incidence Density Denominator Observation"(encounter USQualityCore.Encounter):
  (encounter.hospitalization()) H
    let
      eligible: encounter.hospitalOnsetWindow() intersect "Measurement Period",
      lastEligible: Min({
        ("HOB Event" HOBEvent where HOBEvent.encounter.id = encounter.id).single().indexDate,
        end of eligible
      })
    return H.hospitalDayNumber(lastEligible) - H.hospitalDayNumber(start of eligible) + 1

define "HOB Incidence Density Numerator":
  "HOB Event" HOBEvent
    where HOBEvent.indexDate during "Measurement Period"
    return HOBEvent.encounter

// This observation function is only ever given numerator encounters that are known 
// to be HOB events, so the result is 1 to indicate that the encounter is being counted 
// in the numerator.
define function "HOB Incidence Density Numerator Observation"(encounter USQualityCore.Encounter):
  1

