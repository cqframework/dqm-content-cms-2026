/*
Draft CQL representation of Hospital Onset Bacteremia and Fungemia Surveillance Measure

This is HOB with one difference: the organism taxonomy comes from the SNOMED CT CodeSystem
supplement (HOBOrganismTaxonomySupplement, which retrieves it as data, so each test case includes
it) instead of the CQL list in HOBOrganismTaxonomy. It is included under the alias
HOBOrganismTaxonomy so the logic is otherwise identical to HOB; keep the two in step.
*/
library HOBSupplement

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon

include CQMConcepts version '0.5.000' called CQMConcepts
include CQMElements version '0.5.000' called CQMElements
include HOBOrganismTaxonomySupplement called HOBOrganismTaxonomy

codesystem SNOMEDCT: 'http://snomed.info/sct'

code "Specimen Type - Blood": '119297000' from SNOMEDCT display 'Blood specimen (specimen)'

valueset "Bacterial Skin Commensals": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.24.7.281' // version '20240918' // Was 20241003, verify
//valueset "Community-associated Organisms - HOB Specific": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.24.7.1170' // version '20250930'
// TODO: This value set is not yet available in VSAC
//valueset "Bacterial and Fungal Blood Culture Tests": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.24.7.1231' // version '20220721'
valueset "Bacterial and Fungal Blood Culture Tests": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1190.63' // version '20220721'
valueset "Enteral Medication Route": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1190.74' // version '20240618'
valueset "Intravenous Medication Route": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1190.75' // version '20240618'
// TODO: This value set is not yet available in VSAC - Using a direct-reference code as a stand-in
//valueset "Specimen Type - Blood": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.24.7.315' // version '20250929'
// TODO: This value set is not yet available in VSAC
//valueset "Absolute Neutrophils": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.24.7.1173' // version '20250913'
// TODO: This value set is not yet available in VSAC
//valueset "Antimicrobial Medications - I.V Antibacterials": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.24.7.1215' // version '20260122'
// TODO: This value set is not yet available in VSAC
//valueset "Antimicrobial Medications - Oral Antibacterials": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.24.7.1214' // version '20250813'
// TODO: This value set is not yet available in VSAC
//valueset "Antimicrobials for Bacteremia and Fungemia Surveillance Module": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.24.7.1220' //version '20260205'

parameter "Measurement Period" Interval<DateTime> 
  default Interval[@2026-01-01T00:00:00.0, @2026-01-31T23:59:59.999]

context Patient

define "Bacterial and Fungal Blood Culture Test Results":
  [USQualityCore.LaboratoryResultObservation: "Bacterial and Fungal Blood Culture Tests"] O
    where O.isResulted()

define "Blood Specimen":
  [USCore.SpecimenProfile: "Specimen Type - Blood"] S
    where S.status = 'available'

define "Bacteremia or Fungemia Result":
  "Bacterial and Fungal Blood Culture Test Results" R
    // Equivalence (~) compares codes by code and system only; equality (and so `in` a list)
    // would also require the coding's display to match the taxonomy's.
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

// TODO: Consider this IP:
// https://measures-ci.nhsnlink.org/Library-NHSNAcuteCareHospitalMonthlyInitialPopulation.html

// TODO: Consider "Outpatient Surgery Encounter"?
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

// Just counting, so return 1
define function "HOB Incidence Density Numerator Observation"(encounter USQualityCore.Encounter):
  1

/*
@description: Returns midnight at the start of the given date, as a DateTime with the
precision and timezone offset of the given date time
@comment: Hospital days are counted in the timezone of the hospitalization start, so
midnight takes its offset, not the evaluation's.
NOTE: Proposed for inclusion in CQMConcepts
*/
define function DateTimeWithSamePrecision(_date Date, _dateTime DateTime):
  DateTime(
    year from _date,
    month from _date,
    day from _date,
    if hour from _dateTime is not null then 0 else null,
    if minute from _dateTime is not null then 0 else null,
    if second from _dateTime is not null then 0 else null,
    if millisecond from _dateTime is not null then 0 else null,
    timezoneoffset from _dateTime
  )

/*
@description: Returns the interval of time covering the given hospital days, or null
if the starting day begins after the hospitalization ends
@comment: Hospital day 1 is the date the hospitalization starts, and each day starts at
midnight. The interval starts at midnight on the starting day, or at the start of the
hospitalization if that is later. It ends just before midnight after the ending day, or
at the end of the hospitalization (inclusive) if that is earlier. A null endDayNumber
means through the end of the hospitalization.

NOTE: Proposed for inclusion in CQMConcepts
*/
define fluent function hospitalDays(hospitalization Interval<DateTime>, startDayNumber Integer, endDayNumber Integer):
  hospitalization H
    let
      dayOne: DateTimeWithSamePrecision(date from start of H, start of H),
      daysStart: dayOne + ((startDayNumber - 1) * 1 day),
      daysEnd: dayOne + (endDayNumber * 1 day)
    return
      if daysStart > H.high then null
      else if daysEnd is null or H.high < daysEnd then Interval[Max({ start of H, daysStart }), H.high]
      else Interval[Max({ start of H, daysStart }), daysEnd)

/*
@description: Returns the interval of time covering the given hospital day, or null if
the day begins after the hospitalization ends
@comment: See hospitalDays.

NOTE: Proposed for inclusion in CQMConcepts
*/
define fluent function hospitalDay(hospitalization Interval<DateTime>, dayNumber Integer):
  hospitalization.hospitalDays(dayNumber, dayNumber)

/*
@description: Returns the hospital day number of the given date time: 1 on the date the
hospitalization starts, 2 on the following date, and so on
@comment: Uses difference in days between, which counts calendar dates, so a date time on
the date before the hospitalization starts has a day number of 0. As the CQL specification
defines for calculations at day precision, each date is taken in the timezone offset of its
own value, so the result agrees with hospitalDay when the date time has the same timezone
offset as the start of the hospitalization. Subtracting two day numbers and adding 1 gives
the number of calendar hospital days from one to the other, inclusive.

NOTE: Proposed for inclusion in CQMConcepts
*/
define fluent function hospitalDayNumber(hospitalization Interval<DateTime>, dateTime DateTime):
  (difference in days between start of hospitalization and dateTime) + 1
    
