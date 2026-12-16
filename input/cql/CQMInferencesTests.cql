/*
@description: Tests for the CQMInferences library
@comment: Each test expression is named `Test...` and evaluates to `true` when the test passes.

The test data is in `input/tests/CQMInferencesTests/<patient id>/`, one folder per patient. Patient ids
are GUIDs, as MADiE expects, so each case is identified by its label, the patient's given name (e.g.
`01-Inpatient-Timing`). See the README there for what each case contains. Every expression is evaluated
once per case, so the tests list the expected result for each case they cover, and are `true` for any
other case. Every test must be `true` on every case: `false` or `null` is a failure.

MADiE replaces resource ids that aren't GUIDs with new GUIDs on import, so the tests don't use resource
ids. Each resource has a readable key (e.g. `inp-01-during`) in an identifier with the system
`http://madie.cms.gov/fhir/NamingSystem/<type>-identifiers` (`<type>` the resource type in lowercase),
and the tests check which encounters a definition returns by that key.

The definitions run over the "Measurement Period" parameter of CQMInferences, whose default is 2026
(MADiE passes the measure's Measurement Period, also 2026). Every encounter in the test data ends at
12:00Z, so its date is the same in any time zone the engine normalizes to when it compares at day
precision. The retrieves need the CQMConcepts value set expansions, and the test data uses codes that
are members of them.

NOTE: This library is developed in the dqm-content-cms-2026 repository:
https://github.com/cqframework/dqm-content-cms-2026/blob/main/input/cql/CQMInferencesTests.cql

NOTE: This is in the process of being established as the measure CQMInferencesTests in MADiE:
https://madie.cms.gov/measures/6b222ae15b2a42e93507a708/edit/details/
*/
library CQMInferencesTests version '0.2.000-draft'

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1'

include CQMInferences version '0.6.000-draft'

context Patient

/*
 * Helpers
 */

// The case is the test case label, which is the patient's given name. The patient id (and the name of
// the test case folder) is a GUID, as MADiE expects, so it doesn't say which case this is.
define "Case": FHIRHelpers.ToString(First(Patient.name.given))

// Resources are identified by a readable key (e.g. `inp-01-during`) in an identifier, not by their ids:
// MADiE replaces resource ids that aren't GUIDs with new GUIDs on import. The key's system is
// http://madie.cms.gov/fhir/NamingSystem/<type>-identifiers, <type> the resource type in lowercase.
define function "Key System"(resourceType String):
  'http://madie.cms.gov/fhir/NamingSystem/' + Lower(resourceType) + '-identifiers'

define function "EncounterKey"(encounter FHIR.Encounter):
  singleton from (
    encounter.identifier I
      where I.system = "Key System"('Encounter')
      return I.value.value
  )

define function "EncounterKeys"(encounters List<FHIR.Encounter>):
  encounters E
    return all "EncounterKey"(E)

// True if the encounters have exactly the given keys, in any order
define function "HasEncounterKeys"(encounters List<FHIR.Encounter>, keys List<String>):
  Count(encounters) = Count(keys)
    and "EncounterKeys"(encounters) includes keys

define "Inpatient Keys":
  "EncounterKeys"(CQMInferences."Inpatient Encounter During Measurement Period")

/*
 * Inpatient Encounter During Measurement Period: timing
 * Case 01 has finished inpatient encounters ending at different times relative to the 2026 Measurement
 * Period. An encounter is returned if its period ends during the Measurement Period, at day precision,
 * wherever it starts.
 */

define TestInpatientEndsDuring:
  case "Case"
    when '01-Inpatient-Timing' then 'inp-01-during' in "Inpatient Keys"
    else true
  end

define TestInpatientEndsOnFirstDay:
  case "Case"
    when '01-Inpatient-Timing' then 'inp-01-first-day' in "Inpatient Keys"
    else true
  end

define TestInpatientEndsOnLastDay:
  case "Case"
    when '01-Inpatient-Timing' then 'inp-01-last-day' in "Inpatient Keys"
    else true
  end

// Only the end counts: an encounter that starts before the Measurement Period and ends during it is returned
define TestInpatientStartsBefore:
  case "Case"
    when '01-Inpatient-Timing' then 'inp-01-starts-before' in "Inpatient Keys"
    else true
  end

define TestInpatientEndsBefore:
  case "Case"
    when '01-Inpatient-Timing' then not ('inp-01-ends-before' in "Inpatient Keys")
    else true
  end

define TestInpatientEndsAfter:
  case "Case"
    when '01-Inpatient-Timing' then not ('inp-01-ends-after' in "Inpatient Keys")
    else true
  end

// CQMElements returns only finished encounters
define TestInpatientNotFinished:
  case "Case"
    when '01-Inpatient-Timing' then not ('inp-01-cancelled' in "Inpatient Keys")
    else true
  end

// With no end, whether the encounter ends during the Measurement Period is unknown, so it isn't returned
define TestInpatientNoEnd:
  case "Case"
    when '01-Inpatient-Timing' then not ('inp-01-no-end' in "Inpatient Keys")
    else true
  end

define TestInpatientEncounterDuringMeasurementPeriod:
  case "Case"
    when '01-Inpatient-Timing' then
      "HasEncounterKeys"(
        CQMInferences."Inpatient Encounter During Measurement Period",
        { 'inp-01-during', 'inp-01-first-day', 'inp-01-last-day', 'inp-01-starts-before' }
      )
    when '02-Encounter-Types' then
      "HasEncounterKeys"(CQMInferences."Inpatient Encounter During Measurement Period", { 'inp-02-during' })
    when '03-No-Encounters' then
      not exists CQMInferences."Inpatient Encounter During Measurement Period"
    else true
  end

/*
 * Encounter types
 * Case 02 has one encounter of each type ending during the Measurement Period, and an emergency
 * department, observation and outpatient surgery encounter ending before it. Each definition returns
 * only its own type's encounter. Case 01's encounters are inpatient, apart from a check-up visit
 * (`checkup-01`) in none of the value sets, so the other definitions return nothing for it.
 */

define TestEmergencyDepartmentEncounterDuringMeasurementPeriod:
  case "Case"
    when '01-Inpatient-Timing' then
      not exists CQMInferences."Emergency Department Encounter During Measurement Period"
    when '02-Encounter-Types' then
      "HasEncounterKeys"(CQMInferences."Emergency Department Encounter During Measurement Period", { 'ed-02-during' })
    when '03-No-Encounters' then
      not exists CQMInferences."Emergency Department Encounter During Measurement Period"
    else true
  end

define TestObservationEncounterDuringMeasurementPeriod:
  case "Case"
    when '01-Inpatient-Timing' then
      not exists CQMInferences."Observation Encounter During Measurement Period"
    when '02-Encounter-Types' then
      "HasEncounterKeys"(CQMInferences."Observation Encounter During Measurement Period", { 'obs-02-during' })
    when '03-No-Encounters' then
      not exists CQMInferences."Observation Encounter During Measurement Period"
    else true
  end

define TestOutpatientSurgeryEncounterDuringMeasurementPeriod:
  case "Case"
    when '01-Inpatient-Timing' then
      not exists CQMInferences."Outpatient Surgery Encounter During Measurement Period"
    when '02-Encounter-Types' then
      "HasEncounterKeys"(CQMInferences."Outpatient Surgery Encounter During Measurement Period", { 'surg-02-during' })
    when '03-No-Encounters' then
      not exists CQMInferences."Outpatient Surgery Encounter During Measurement Period"
    else true
  end

/*
 * Combined result
 */

// True only if every test in this library is true, for use as the population criteria of a Cohort
// measure. It uses `and` rather than AllTrue(), which ignores nulls, so that a null test fails it.
// It must list each Test define; .claude/skills/cql/check_results.py checks this.
define _Passed:
  TestInpatientEndsDuring
    and TestInpatientEndsOnFirstDay
    and TestInpatientEndsOnLastDay
    and TestInpatientStartsBefore
    and TestInpatientEndsBefore
    and TestInpatientEndsAfter
    and TestInpatientNotFinished
    and TestInpatientNoEnd
    and TestInpatientEncounterDuringMeasurementPeriod
    and TestEmergencyDepartmentEncounterDuringMeasurementPeriod
    and TestObservationEncounterDuringMeasurementPeriod
    and TestOutpatientSurgeryEncounterDuringMeasurementPeriod
