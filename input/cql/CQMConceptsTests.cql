/*
@description: Tests for the CQMConcepts library
@comment: Each test expression is named `Test...` and evaluates to `true` when the test passes.

The fixtures build their resources inline with FHIRBuilders, so most tests need neither patient data
nor terminology. Fixture codings are built from code systems and codes declared in this library rather
than from the CQMConcepts code declarations, so that a wrong system or code in CQMConcepts makes a test
fail instead of being reproduced in the fixture. The exceptions are:
* The value set tests check that a known member code is in each CQMConcepts value set, so they need
  expansions of those value sets.
* The profile tests run the functions over retrieved US Quality Core resources. They check that the
  FHIR-typed overloads resolve for profiled inputs, and are invariants that must hold for whatever data
  is loaded. With no data loaded they are vacuously true.
* The TESTING SUPPORT tests check the CQMConcepts retrieves by value set, so they need patient data.
* The Condition and AllergyIntolerance tests read their resources from patient data, by key: the
  functions test the type of the onset and abatement, which MADiE's engine can't do for a value built
  in CQL.
* The toActivityExtent() tests read ServiceRequests from patient data, by key, for the same reason:
  codeOptions() and notDoneValueSet() cast the extension value with `as`. That works on retrieved data,
  but not on a fixture built in CQL.
The patient data is in `input/tests/CQMConceptsTests/<patient id>/`, one folder per case (see the README
there). Patient ids are GUIDs, as MADiE expects, so each case is identified by its label, the patient's
given name, and resources by a readable key in an identifier, since MADiE replaces resource ids. The
tests that use patient data are case tests, `true` for any case they don't cover. Every other test is
evaluated, with the same result, for every case.

`TestDiagnosticReportHasCategoryCodeCase` is expected to fail until an engine issue is fixed, and is
left out of `_Passed` until then; see the comment on that test.

The single-valued accessors (`flowRate()`, `concentration()`, `industry()`, `ccn()`, `ein()`) are
documented to throw when more than one matching element is present. That behavior cannot be expressed
as a passing Boolean test, so it is not covered here.

NOTE: This library is developed in the dqm-content-cms-2026 repository:
https://github.com/cqframework/dqm-content-cms-2026/blob/main/input/cql/CQMConceptsTests.cql

NOTE: This measure is in draft in MADiE:
https://madie.cms.gov/measures/6b2ffb115b2a42e93507c84e/edit/details/
*/
library CQMConceptsTests version '0.3.000-draft'

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1'

include CQMConcepts version '0.7.000-draft'
include FHIRBuilders version '0.2.000' called Build

codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "LOINC": 'http://loinc.org'
codesystem "ActCode": 'http://terminology.hl7.org/CodeSystem/v3-ActCode'
codesystem "RoleCode": 'http://terminology.hl7.org/CodeSystem/v3-RoleCode'
// NOTE: Codesystems not found in MADiE (MADiE rejects a codesystem declaration it doesn't support, so
// the codes from these systems are built with Code selectors below, or the tests are commented out):
//codesystem "Industry CDC Census 2010": 'urn:oid:2.16.840.1.114222.4.11.7900'
//codesystem "DiagnosticServiceSectionCodes": 'http://terminology.hl7.org/CodeSystem/v2-0074'
//codesystem "USCoreCarePlanCategoryCodes": 'http://hl7.org/fhir/us/core/CodeSystem/careplan-category'
codesystem "HSLOC": 'https://www.cdc.gov/nhsn/cdaportal/terminology/codesystem/hsloc.html'

// Code systems that are deliberately not the ones the CQMConcepts terminology uses. MADiE doesn't
// support these declarations: "Example Code" builds codes in the example.org/codes system with a Code
// selector, and the other two are used only by the CarePlan and DiagnosticReport tests commented out below.
//codesystem "Example CarePlan Category": 'http://example.org/careplan-category'
//codesystem "Example Section": 'http://example.org/section'
//codesystem "Example Codes": 'http://example.org/codes'

// Category codes
// NOTE: Codesystems not found in MADiE (see above):
//code "Laboratory": 'LAB' from "DiagnosticServiceSectionCodes" display 'Laboratory'
//code "Radiology": 'RAD' from "DiagnosticServiceSectionCodes" display 'Radiology'
//code "Assess and Plan": 'assess-plan' from "USCoreCarePlanCategoryCodes" display 'Assess and Plan'
code "Laboratory procedure": '108252007' from "SNOMEDCT" display 'Laboratory procedure'
code "Imaging": '363679005' from "SNOMEDCT" display 'Imaging'

// Encounter and location type codes. Each must be a member of the CQMConcepts value set named in its comment.
code "Emergency department patient visit": '4525004' from "SNOMEDCT" display 'Emergency department patient visit' // "Emergency Department Visit"
code "Hospital admission": '32485007' from "SNOMEDCT" display 'Hospital admission' // "Encounter Inpatient"
code "Admission to observation unit": '448951000124107' from "SNOMEDCT" display 'Admission to observation unit' // "Observation Services"
code "Ambulatory surgery": '110468005' from "SNOMEDCT" display 'Ambulatory surgery' // "Outpatient Surgery Service"
code "Medical Critical Care": '1027-2' from "HSLOC" display 'Medical Critical Care' // "Intensive Care Unit"

context Patient

/*
 * Patient data helpers
 */

// The case is the test case label, which is the patient's given name. The patient id (and the name of
// the test case folder) is a GUID, as MADiE expects, so it doesn't say which case this is.
define "Case": FHIRHelpers.ToString(First(Patient.name.given))

// Resources are identified by a readable key (e.g. `inp-01`) in an identifier, not by their ids:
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

// True if the encounters have exactly the given keys, in any order. (Key functions are named per
// resource type, e.g. "EncounterKey", rather than overloaded, for the MADiE engine.)
define function "HasEncounterKeys"(encounters List<FHIR.Encounter>, keys List<String>):
  Count(encounters) = Count(keys)
    and (encounters E return all "EncounterKey"(E)) includes keys

/*
 * Fixture builders
 */

// Components are told apart by code and value rather than by id: Element.id is a System.String in the
// model info, but the engine can't set it at runtime
define function "Component"(code FHIR.CodeableConcept, value System.Quantity):
  FHIR.Observation.Component {
    code: code,
    value: Build.Quantity(value)
  }

define function "Test Observation"(code FHIR.CodeableConcept, components List<FHIR.Observation.Component>):
  FHIR.Observation {
    id: Build.id('test-observation'),
    status: FHIR.ObservationStatus { value: 'final' },
    code: code,
    component: components
  }

define function "Test CarePlan"(categories List<FHIR.CodeableConcept>):
  FHIR.CarePlan {
    id: Build.id('test-careplan'),
    status: FHIR.CarePlanStatus { value: 'active' },
    intent: FHIR.CarePlanIntent { value: 'plan' },
    category: categories,
    subject: Build.Reference('Patient/test-patient')
  }

define function "Test DiagnosticReport"(categories List<FHIR.CodeableConcept>):
  FHIR.DiagnosticReport {
    id: Build.id('test-diagnosticreport'),
    status: FHIR.DiagnosticReportStatus { value: 'final' },
    category: categories,
    code: Build.CodeableConcept(Code '24323-8' from "LOINC")
  }

define function "Test ServiceRequest"(categories List<FHIR.CodeableConcept>):
  FHIR.ServiceRequest {
    id: Build.id('test-servicerequest'),
    status: FHIR.ServiceRequestStatus { value: 'active' },
    intent: FHIR.ServiceRequestIntent { value: 'order' },
    category: categories,
    subject: Build.Reference('Patient/test-patient')
  }

define function "Test Organization"(identifiers List<FHIR.Identifier>):
  FHIR.Organization {
    id: Build.id('test-organization'),
    identifier: identifiers
  }

define function "Test Practitioner"(identifiers List<FHIR.Identifier>):
  FHIR.Practitioner {
    id: Build.id('test-practitioner'),
    identifier: identifiers
  }

define function "Values"(values List<FHIR.string>):
  values V
    return V.value

// The Condition and AllergyIntolerance tests read resources from case 03 rather than building them in
// CQL: the functions call FHIRCommon's toInterval() and abatementInterval(), which test the type of the
// onset and abatement with `is`, and MADiE's engine (cql-execution) can't test the type of a value built
// with an instance selector (https://github.com/cqframework/cql-execution/issues/391). Each resource has
// a key saying what it has, e.g. `cond-resolved-periods`; the dates are the ones defined below.
define "Periods Case": "Case" = '03-Condition-Allergy-Periods'

define function "ConditionKey"(condition FHIR.Condition):
  singleton from (
    condition.identifier I
      where I.system = "Key System"('Condition')
      return I.value.value
  )

define function "AllergyIntoleranceKey"(allergyIntolerance FHIR.AllergyIntolerance):
  singleton from (
    allergyIntolerance.identifier I
      where I.system = "Key System"('AllergyIntolerance')
      return I.value.value
  )

define function "Find Condition"(key String):
  singleton from (
    [USQualityCore.ConditionProblemsHealthConcerns] C
      where "ConditionKey"(C) = key
  )

define function "Find AllergyIntolerance"(key String):
  singleton from (
    [USQualityCore.AllergyIntolerance] A
      where "AllergyIntoleranceKey"(A) = key
  )

// The toActivityExtent() tests read ServiceRequests from case 04 for the same reason: codeOptions() and
// notDoneValueSet() cast the extension value with `as`. That works on retrieved data, which is what
// measures pass in, but MADiE's engine can't do it for a fixture built in CQL.
define "Activity Extent Case": "Case" = '04-Activity-Extent'

define function "ServiceRequestKey"(serviceRequest FHIR.ServiceRequest):
  singleton from (
    serviceRequest.identifier I
      where I.system = "Key System"('ServiceRequest')
      return I.value.value
  )

define function "Find ServiceRequest"(key String):
  singleton from (
    [USQualityCore.ServiceRequest] S
      where "ServiceRequestKey"(S) = key
  )

// Retrieves filter by profile, so the negation ServiceRequests are only returned by this retrieve
define function "Find ServiceNotRequested"(key String):
  singleton from (
    [USQualityCore.ServiceNotRequested] S
      where "ServiceRequestKey"(S) = key
  )

// A closed null end boundary: the period is ongoing, so end of returns the maximum DateTime
define function "Is Ongoing From"(period Interval<DateTime>, start DateTime):
  start of period = start
    and period.highClosed
    and end of period = maximum DateTime

// An open null end boundary: the end is unknown, so end of returns null
define function "Has Unknown End From"(period Interval<DateTime>, start DateTime):
  start of period = start
    and not period.highClosed
    and end of period is null

// Closed null boundaries at both ends: an active period with no start, present from the beginning of
// time and ongoing. This doesn't test `start of` or `end of`, which cql-execution (MADiE) evaluates to
// null for an interval whose boundaries are both null (see TestPeriodActiveNullStartBoundaries).
define function "Is Ongoing From Beginning"(period Interval<DateTime>):
  period is not null
    and period.lowClosed
    and period.highClosed

// An open null start boundary: the start is unknown, so start of returns null
define function "Has Unknown Start To"(period Interval<DateTime>, end DateTime):
  not period.lowClosed
    and start of period is null
    and end of period = end
    and period.highClosed

/*
 * Fixtures
 */

// A code from a code system that is not the one the CQMConcepts terminology uses
define function "Example Code"(code String):
  Code { code: code, system: 'http://example.org/codes' }

// An industry code (CDC Census 2010), the value of the occupation's industry component
define "Industry Code": Code { code: '621111', system: 'urn:oid:2.16.840.1.114222.4.11.7900' }

define "Concept Without Codings": FHIR.CodeableConcept { coding: List<FHIR.Coding>{} }
define "No Categories": List<FHIR.CodeableConcept>{}
define "No Components": List<FHIR.Observation.Component>{}
define "No Identifiers": List<FHIR.Identifier>{}

define "Pulse Oximetry Code":
  Build.CodeableConcept(Concept { Code '59408-5' from "LOINC", Code '2708-6' from "LOINC" })

define "Flow Rate Component":
  "Component"(Build.CodeableConcept(Code '3151-8' from "LOINC"), 2 'L/min')

define "Concentration Component":
  "Component"(Build.CodeableConcept(Code '3150-0' from "LOINC"), 30 '%')

// A component that matches none of the accessors
define "Heart Rate Component":
  "Component"(Build.CodeableConcept(Code '8867-4' from "LOINC"), 72 '/min')

define "Pulse Oximetry":
  "Test Observation"("Pulse Oximetry Code", { "Heart Rate Component", "Flow Rate Component", "Concentration Component" })

define "Pulse Oximetry Without Components":
  "Test Observation"("Pulse Oximetry Code", "No Components")

define "Industry Component":
  FHIR.Observation.Component {
    code: Build.CodeableConcept(Code '86188-0' from "LOINC"),
    value: Build.CodeableConcept("Industry Code")
  }

define "Occupation":
  "Test Observation"(Build.CodeableConcept(Code '11341-5' from "LOINC"), { "Industry Component" })

define "NPI System": 'http://hl7.org/fhir/sid/us-npi'
define "CLIA System": 'urn:oid:2.16.840.1.113883.4.7'
define "NAIC System": 'urn:oid:2.16.840.1.113883.6.300'
define "CCN System": 'http://terminology.hl7.org/NamingSystem/CMSCertificationNumber'
define "EIN System": 'urn:oid:2.16.840.1.113883.4.4'

define "Organization With Identifiers":
  "Test Organization"({
    Build.Identifier("NPI System", '1234567893'),
    Build.Identifier("NPI System", '1245319599'),
    Build.Identifier("CLIA System", '12D4567890'),
    Build.Identifier("NAIC System", '12345'),
    Build.Identifier("CCN System", '123456'),
    Build.Identifier("EIN System", '12-3456789'),
    Build.Identifier('http://example.org/local-ids', 'local-1')
  })

define "Practitioner With Identifiers":
  "Test Practitioner"({
    Build.Identifier("NPI System", '9941339100'),
    Build.Identifier("EIN System", '98-7654321'),
    // A CLIA identifier on a practitioner is not one of its slices, and must not be read as an NPI or EIN
    Build.Identifier("CLIA System", '12D4567890')
  })

// Dates of the Condition and AllergyIntolerance resources in case 03, also used by the Period tests.
// Each is distinct, so a test can tell which one a function picked. An onset Period runs from
// "Onset Date" to "Onset Period End", an abatement Period from "Abatement Period Start" to
// "Abatement Date".
define "Onset Date": @2024-01-10T12:00:00.000Z
define "Onset Period End": @2024-01-20T12:00:00.000Z
define "Asserted Date": @2024-01-12T12:00:00.000Z
define "Recorded Date": @2024-01-15T12:00:00.000Z
define "Abatement Period Start": @2024-05-01T12:00:00.000Z
define "Abatement Date": @2024-06-01T12:00:00.000Z

/*
 * toDateInterval
 */

define TestToDateInterval:
  Interval[@2024-03-01T08:00:00.000Z, @2024-03-05T10:00:00.000Z].toDateInterval()
    = Interval[@2024-03-01, @2024-03-05]

define TestToDateIntervalSameDay:
  Interval[@2024-03-01T08:00:00.000Z, @2024-03-01T10:00:00.000Z].toDateInterval()
    = Interval[@2024-03-01, @2024-03-01]

define TestToDateIntervalEndOfDayBoundaries:
  Interval[@2024-03-01T00:00:00.000Z, @2024-03-01T23:59:59.999Z].toDateInterval()
    = Interval[@2024-03-01, @2024-03-01]

define TestToDateIntervalLeapDay:
  Interval[@2024-02-28T12:00:00.000Z, @2024-03-01T12:00:00.000Z].toDateInterval()
    = Interval[@2024-02-28, @2024-03-01]

define TestToDateIntervalIsClosed:
  Interval(@2024-03-01T08:00:00.000Z, @2024-03-05T10:00:00.000Z).toDateInterval().lowClosed
    and Interval(@2024-03-01T08:00:00.000Z, @2024-03-05T10:00:00.000Z).toDateInterval().highClosed

// An open boundary is resolved to its successor or predecessor before the date is extracted, so an
// open boundary at a day edge moves the resulting date
define TestToDateIntervalOpenBoundariesAtDayEdge:
  Interval(@2024-03-01T23:59:59.999Z, @2024-03-05T00:00:00.000Z).toDateInterval()
    = Interval[@2024-03-02, @2024-03-04]

define TestToDateIntervalKeepsLocalDate:
  Interval[@2024-03-01T22:00:00.000-05:00, @2024-03-02T22:00:00.000-05:00].toDateInterval()
    = Interval[@2024-03-01, @2024-03-02]

// A closed null boundary is unbounded, not unknown: the end of the input is the maximum DateTime
define TestToDateIntervalNullEnd:
  Interval[@2024-03-01T08:00:00.000Z, null as DateTime].toDateInterval()
    = Interval[@2024-03-01, date from maximum DateTime]

define TestToDateIntervalUnknownStart:
  start of Interval(null as DateTime, @2024-03-05T10:00:00.000Z].toDateInterval() is null
    and end of Interval(null as DateTime, @2024-03-05T10:00:00.000Z].toDateInterval() = @2024-03-05

define TestToDateIntervalUnknownStartAndEnd:
  start of Interval(null as DateTime, null as DateTime).toDateInterval() is null
    and end of Interval(null as DateTime, null as DateTime).toDateInterval() is null

// An open null boundary is unknown, and stays unknown, so the end of the result is null
define TestToDateIntervalUnknownEnd:
  start of Interval[@2024-03-01T08:00:00.000Z, null as DateTime).toDateInterval() = @2024-03-01
    and end of Interval[@2024-03-01T08:00:00.000Z, null as DateTime).toDateInterval() is null

define TestToDateIntervalNull:
  (null as Interval<DateTime>).toDateInterval() is null

/*
 * lengthInDays
 */

define TestLengthInDays:
  Interval[@2024-03-01T08:00:00.000Z, @2024-03-05T10:00:00.000Z].lengthInDays() = 4

define TestLengthInDaysSameDay:
  Interval[@2024-03-01T00:00:00.000Z, @2024-03-01T23:59:59.999Z].lengthInDays() = 0

// Calendar days are counted, so a short stay that crosses midnight is one day
define TestLengthInDaysCrossesMidnight:
  Interval[@2024-03-01T23:00:00.000Z, @2024-03-02T01:00:00.000Z].lengthInDays() = 1

// And a stay just short of 48 hours that crosses midnight once is still one day
define TestLengthInDaysNearlyTwoDays:
  Interval[@2024-03-01T00:00:00.000Z, @2024-03-02T23:59:59.999Z].lengthInDays() = 1

define TestLengthInDaysLeapYear:
  Interval[@2024-02-28T12:00:00.000Z, @2024-03-01T12:00:00.000Z].lengthInDays() = 2

define TestLengthInDaysNonLeapYear:
  Interval[@2023-02-28T12:00:00.000Z, @2023-03-01T12:00:00.000Z].lengthInDays() = 1

define TestLengthInDaysYearBoundary:
  Interval[@2024-12-31T12:00:00.000Z, @2025-01-01T12:00:00.000Z].lengthInDays() = 1

define TestLengthInDaysOpenEndAtMidnight:
  Interval[@2024-03-01T00:00:00.000Z, @2024-03-02T00:00:00.000Z).lengthInDays() = 0

// A closed null boundary is unbounded, so the length runs to the maximum DateTime
define TestLengthInDaysNullEnd:
  Interval[@2024-03-01T08:00:00.000Z, null as DateTime].lengthInDays()
    = difference in days between @2024-03-01T08:00:00.000Z and maximum DateTime

// An open null boundary is unknown, so the length is unknown
define TestLengthInDaysUnknownEnd:
  Interval[@2024-03-01T08:00:00.000Z, null as DateTime).lengthInDays() is null

define TestLengthInDaysNull:
  (null as Interval<DateTime>).lengthInDays() is null

/*
 * hasCategory(CarePlan)
 */

/*
CodeSystem not available in MADiE environment (see above)
define TestCarePlanHasCategory:
  "Test CarePlan"({ Build.CodeableConcept(Code 'assess-plan' from "USCoreCarePlanCategoryCodes") })
    .hasCategory("Assess and Plan")

define TestCarePlanHasCategoryAmongSeveral:
  "Test CarePlan"({
    Build.CodeableConcept(Code '734163000' from "SNOMEDCT"),
    Build.CodeableConcept(Code 'assess-plan' from "USCoreCarePlanCategoryCodes")
  }).hasCategory("Assess and Plan")

define TestCarePlanHasCategoryWrongCode:
  not "Test CarePlan"({ Build.CodeableConcept(Code '734163000' from "SNOMEDCT") }).hasCategory("Assess and Plan")

define TestCarePlanHasCategoryWrongSystem:
  not "Test CarePlan"({ Build.CodeableConcept(Code 'assess-plan' from "Example CarePlan Category") }).hasCategory("Assess and Plan")

define TestCarePlanHasCategoryNoCategories:
  not "Test CarePlan"("No Categories").hasCategory("Assess and Plan")

define TestCarePlanHasCategoryNullCategory:
  not "Test CarePlan"({ Build.CodeableConcept(Code 'assess-plan' from "USCoreCarePlanCategoryCodes") })
    .hasCategory(null as Code)
*/

/*
 * hasCategory(DiagnosticReport)
 */

/*
CodeSystem not available in MADiE environment (see above)
define TestDiagnosticReportHasCategory:
  "Test DiagnosticReport"({ Build.CodeableConcept(Code 'LAB' from "DiagnosticServiceSectionCodes") })
    .hasCategory("Laboratory")

// A category is matched by any of its codings
define TestDiagnosticReportHasCategoryMatchesAnyCoding:
  "Test DiagnosticReport"({
    Build.CodeableConcept(Concept {
      Code 'LP29684-5' from "LOINC",
      Code 'RAD' from "DiagnosticServiceSectionCodes"
    })
  }).hasCategory("Radiology")

define TestDiagnosticReportHasCategoryAmongSeveral:
  "Test DiagnosticReport"({
    Build.CodeableConcept(Code 'RAD' from "DiagnosticServiceSectionCodes"),
    Build.CodeableConcept(Code 'LAB' from "DiagnosticServiceSectionCodes")
  }).hasCategory("Laboratory")

define TestDiagnosticReportHasCategoryWrongCode:
  not "Test DiagnosticReport"({ Build.CodeableConcept(Code 'RAD' from "DiagnosticServiceSectionCodes") })
    .hasCategory("Laboratory")

define TestDiagnosticReportHasCategoryWrongSystem:
  not "Test DiagnosticReport"({ Build.CodeableConcept(Code 'LAB' from "Example Section") })
    .hasCategory("Laboratory")

// Code equivalence respects the case sensitivity declared by the code system, and v2-0074 is case
// sensitive, so a code that differs only in case does not match.
// NOTE: This test currently FAILS. The engine (VS Code CQL extension 0.9.8, engine 4.9.0) compares the
// codes case-insensitively, so hasCategory() returns true.
// TODO: Log an engine issue: code equivalence should respect the case sensitivity declared by the code
// system (CodeSystem.caseSensitive).
define TestDiagnosticReportHasCategoryCodeCase:
  not "Test DiagnosticReport"({ Build.CodeableConcept(Code 'lab' from "DiagnosticServiceSectionCodes") })
    .hasCategory("Laboratory")

define TestDiagnosticReportHasCategoryNoCategories:
  not "Test DiagnosticReport"("No Categories").hasCategory("Laboratory")

define TestDiagnosticReportHasCategoryEmptyCategory:
  not "Test DiagnosticReport"({ "Concept Without Codings" }).hasCategory("Laboratory")
*/

/*
 * hasCategory(ServiceRequest)
 */

define TestServiceRequestHasCategory:
  "Test ServiceRequest"({ Build.CodeableConcept(Code '108252007' from "SNOMEDCT") })
    .hasCategory("Laboratory procedure")

// The display is not part of code equivalence
define TestServiceRequestHasCategoryIgnoresDisplay:
  "Test ServiceRequest"({
    Build.CodeableConcept(Code '108252007' from "SNOMEDCT" display 'Some other display')
  }).hasCategory("Laboratory procedure")

define TestServiceRequestHasCategoryAmongSeveral:
  "Test ServiceRequest"({
    Build.CodeableConcept(Code '363679005' from "SNOMEDCT"),
    Build.CodeableConcept(Code '108252007' from "SNOMEDCT")
  }).hasCategory("Imaging")

define TestServiceRequestHasCategoryWrongCode:
  not "Test ServiceRequest"({ Build.CodeableConcept(Code '363679005' from "SNOMEDCT") })
    .hasCategory("Laboratory procedure")

define TestServiceRequestHasCategoryNoCategories:
  not "Test ServiceRequest"("No Categories").hasCategory("Laboratory procedure")

/*
 * flowRate, concentration, and industry
 */

define TestFlowRate:
  "Pulse Oximetry".flowRate().code ~ Code '3151-8' from "LOINC"

define TestFlowRateValue:
  ("Pulse Oximetry".flowRate().value as FHIR.Quantity) = 2 'L/min'

define TestFlowRateMissing:
  "Test Observation"("Pulse Oximetry Code", { "Concentration Component", "Heart Rate Component" })
    .flowRate() is null

define TestFlowRateNoComponents:
  "Pulse Oximetry Without Components".flowRate() is null

define TestFlowRateWrongSystem:
  "Test Observation"("Pulse Oximetry Code", {
    "Component"(Build.CodeableConcept("Example Code"('3151-8')), 2 'L/min')
  }).flowRate() is null

define TestConcentration:
  "Pulse Oximetry".concentration().code ~ Code '3150-0' from "LOINC"

define TestConcentrationValue:
  ("Pulse Oximetry".concentration().value as FHIR.Quantity) = 30 '%'

define TestConcentrationMissing:
  "Test Observation"("Pulse Oximetry Code", { "Flow Rate Component", "Heart Rate Component" })
    .concentration() is null

define TestConcentrationNoComponents:
  "Pulse Oximetry Without Components".concentration() is null

// The accessors read their component by code alone, so they do not depend on the observation code
define TestFlowRateNotPulseOximetry:
  "Test Observation"(Build.CodeableConcept(Code '8867-4' from "LOINC"), { "Flow Rate Component" }).flowRate().code ~ Code '3151-8' from "LOINC"

define TestIndustry:
  "Occupation".industry().code ~ Code '86188-0' from "LOINC"

define TestIndustryValue:
  ("Occupation".industry().value as FHIR.CodeableConcept) ~ "Industry Code"

define TestIndustryMissing:
  "Pulse Oximetry".industry() is null

define TestIndustryNoComponents:
  "Test Observation"(Build.CodeableConcept(Code '11341-5' from "LOINC"), "No Components").industry() is null

/*
 * isPulseOximetry
 */

define TestIsPulseOximetry:
  "Pulse Oximetry".isPulseOximetry()

define TestIsPulseOximetryCodingOrder:
  "Test Observation"(
    Build.CodeableConcept(Concept { Code '2708-6' from "LOINC", Code '59408-5' from "LOINC" }),
    "No Components"
  ).isPulseOximetry()

define TestIsPulseOximetryWithAdditionalCoding:
  "Test Observation"(
    Build.CodeableConcept(Concept {
      Code '59408-5' from "LOINC",
      Code '431314004' from "SNOMEDCT",
      Code '2708-6' from "LOINC"
    }),
    "No Components"
  ).isPulseOximetry()

define TestIsPulseOximetryPulseOxOnly:
  not "Test Observation"(Build.CodeableConcept(Code '59408-5' from "LOINC"), "No Components").isPulseOximetry()

define TestIsPulseOximetryO2SatOnly:
  not "Test Observation"(Build.CodeableConcept(Code '2708-6' from "LOINC"), "No Components").isPulseOximetry()

define TestIsPulseOximetryOtherCode:
  not "Test Observation"(Build.CodeableConcept(Code '8867-4' from "LOINC"), "No Components").isPulseOximetry()

define TestIsPulseOximetryWrongSystem:
  not "Test Observation"(
    Build.CodeableConcept(Concept { codes: { "Example Code"('59408-5'), "Example Code"('2708-6') } }),
    "No Components"
  ).isPulseOximetry()

define TestIsPulseOximetryNoCodings:
  not "Test Observation"("Concept Without Codings", "No Components").isPulseOximetry()

/*
 * Organization identifiers
 */

define TestOrganizationNpi:
  "Values"("Organization With Identifiers".npi()) = { '1234567893', '1245319599' }

define TestOrganizationClia:
  "Values"("Organization With Identifiers".clia()) = { '12D4567890' }

define TestOrganizationNaic:
  "Values"("Organization With Identifiers".naic()) = { '12345' }

define TestOrganizationCcn:
  "Organization With Identifiers".ccn() = '123456'

define TestOrganizationEin:
  "Organization With Identifiers".ein() = '12-3456789'

define TestOrganizationIdentifiersNone:
  not exists ("Test Organization"("No Identifiers").npi())
    and not exists ("Test Organization"("No Identifiers").clia())
    and not exists ("Test Organization"("No Identifiers").naic())
    and "Test Organization"("No Identifiers").ccn() is null
    and "Test Organization"("No Identifiers").ein() is null

define TestOrganizationIdentifiersOtherSystemOnly:
  not exists ("Test Organization"({ Build.Identifier('http://example.org/local-ids', 'local-1') }).npi())
    and "Test Organization"({ Build.Identifier('http://example.org/local-ids', 'local-1') }).ccn() is null

// Identifier systems are uris, compared exactly
define TestOrganizationNpiSystemIsExact:
  not exists ("Test Organization"({ Build.Identifier('http://hl7.org/fhir/sid/us-npi/', '1234567893') }).npi())
    and not exists ("Test Organization"({ Build.Identifier('HTTP://HL7.ORG/FHIR/SID/US-NPI', '1234567893') }).npi())

define TestOrganizationIdentifierWithoutSystem:
  not exists ("Test Organization"({ Build.Identifier(null, '1234567893') }).npi())

/*
 * Practitioner identifiers
 */

define TestPractitionerNpi:
  "Values"("Practitioner With Identifiers".npi()) = { '9941339100' }

define TestPractitionerEin:
  "Practitioner With Identifiers".ein() = '98-7654321'

define TestPractitionerIdentifiersNone:
  not exists ("Test Practitioner"("No Identifiers").npi())
    and "Test Practitioner"("No Identifiers").ein() is null

define TestPractitionerNpiExcludesOtherSystems:
  not exists ("Test Practitioner"({ Build.Identifier("CLIA System", '12D4567890') }).npi())
    and "Test Practitioner"({ Build.Identifier("CLIA System", '12D4567890') }).ein() is null

/*
 * Period
 */

// An active period is ongoing: the end boundary is closed and null, i.e. unbounded
define TestPeriodActive:
  "Is Ongoing From"(CQMConcepts.Period("Onset Date", null, true), "Onset Date")

define TestPeriodActiveIgnoresEnd:
  "Is Ongoing From"(CQMConcepts.Period("Onset Date", "Abatement Date", true), "Onset Date")

define TestPeriodInactive:
  CQMConcepts.Period("Onset Date", "Abatement Date", false) = Interval["Onset Date", "Abatement Date"]

define TestPeriodInactiveIsClosed:
  CQMConcepts.Period("Onset Date", "Abatement Date", false).lowClosed
    and CQMConcepts.Period("Onset Date", "Abatement Date", false).highClosed

// An inactive period with no end has ended at an unknown time: the end boundary is open and null
define TestPeriodInactiveUnknownEnd:
  "Has Unknown End From"(CQMConcepts.Period("Onset Date", null, false), "Onset Date")

// An unknown active status is treated as not active
define TestPeriodNullIsActive:
  CQMConcepts.Period("Onset Date", "Abatement Date", null) = Interval["Onset Date", "Abatement Date"]

define TestPeriodNullIsActiveUnknownEnd:
  "Has Unknown End From"(CQMConcepts.Period("Onset Date", null, null), "Onset Date")

// A null start is unknown (FHIR semantics): the start boundary is open and null
define TestPeriodNullStart:
  "Has Unknown Start To"(CQMConcepts.Period(null, "Abatement Date", false), "Abatement Date")

// A start after the end would make an invalid interval: the start is unknown instead
define TestPeriodStartAfterEnd:
  "Has Unknown Start To"(CQMConcepts.Period("Abatement Date", "Onset Date", false), "Onset Date")

// A time and a date on the same day can't be ordered (the comparison is null), so the start is unknown
define TestPeriodStartOrderUncertain:
  "Has Unknown Start To"(CQMConcepts.Period(@2024-06-01T12:00:00.000Z, DateTime(2024, 6, 1), false), DateTime(2024, 6, 1))

// An active period with no start is present from the beginning of time (as prevalenceInterval() was in
// earlier versions), not unknown: both boundaries are closed and null
define TestPeriodActiveNullStart:
  "Is Ongoing From Beginning"(CQMConcepts.Period(null, null, true))

// ... even with an end, which an active period ignores
define TestPeriodActiveNullStartIgnoresEnd:
  "Is Ongoing From Beginning"(CQMConcepts.Period(null, "Abatement Date", true))

// The boundaries of an active period with no start are the minimum and maximum DateTime
define TestPeriodActiveNullStartBoundaries:
  start of CQMConcepts.Period(null, null, true) = minimum DateTime
    and end of CQMConcepts.Period(null, null, true) = maximum DateTime
    and CQMConcepts.Period(null, null, true) contains "Onset Date"

// ... and for an inactive period with no end: both boundaries are open and null
define TestPeriodInactiveNullStartUnknownEnd:
  not CQMConcepts.Period(null, null, false).lowClosed
    and start of CQMConcepts.Period(null, null, false) is null
    and not CQMConcepts.Period(null, null, false).highClosed
    and end of CQMConcepts.Period(null, null, false) is null

/*
 * Period(start, end): FHIR Period semantics, with no active status. A missing start is unknown, and a
 * missing end means the period is ongoing.
 */

define TestPeriodFHIR:
  CQMConcepts.Period("Onset Date", "Abatement Date") = Interval["Onset Date", "Abatement Date"]
    and CQMConcepts.Period("Onset Date", "Abatement Date").lowClosed
    and CQMConcepts.Period("Onset Date", "Abatement Date").highClosed

define TestPeriodFHIRSameStartAndEnd:
  CQMConcepts.Period("Onset Date", "Onset Date") = Interval["Onset Date", "Onset Date"]

// A missing end is ongoing: the end boundary is closed and null, i.e. unbounded
define TestPeriodFHIRNoEnd:
  "Is Ongoing From"(CQMConcepts.Period("Onset Date", null), "Onset Date")

// A missing start is unknown: the start boundary is open and null
define TestPeriodFHIRNullStart:
  "Has Unknown Start To"(CQMConcepts.Period(null, "Abatement Date"), "Abatement Date")

// A start after the end would make an invalid interval: the start is unknown instead
define TestPeriodFHIRStartAfterEnd:
  "Has Unknown Start To"(CQMConcepts.Period("Abatement Date", "Onset Date"), "Onset Date")

// A time and a date on the same day can't be ordered (the comparison is null), so the start is unknown
define TestPeriodFHIRStartOrderUncertain:
  "Has Unknown Start To"(CQMConcepts.Period(@2024-06-01T12:00:00.000Z, DateTime(2024, 6, 1)), DateTime(2024, 6, 1))

// No start and no end: an unknown start and an ongoing end. This doesn't test `end of`, which cql-execution
// (MADiE) evaluates to null for an interval whose boundaries are both null.
define TestPeriodFHIRNullStartAndEnd:
  not CQMConcepts.Period(null, null).lowClosed
    and start of CQMConcepts.Period(null, null) is null
    and CQMConcepts.Period(null, null).highClosed

/*
 * knownStart
 */

define TestKnownStart:
  Interval["Onset Date", "Abatement Date"].knownStart() = "Onset Date"

// A closed null start is the minimum DateTime for `start of`, but unknown for knownStart()
define TestKnownStartClosedNull:
  Interval[null as DateTime, "Abatement Date"].knownStart() is null

define TestKnownStartOpenNull:
  Interval(null as DateTime, "Abatement Date"].knownStart() is null

define TestKnownStartNull:
  (null as Interval<DateTime>).knownStart() is null

/*
 * hasKnownStart, hasKnownEnd
 * Each is true only for a boundary that is neither null (open or closed) nor the minimum (or maximum)
 * DateTime, and false, not null, for a null interval.
 */

define TestHasKnownStart:
  Interval["Onset Date", "Abatement Date"].hasKnownStart()

define TestHasKnownStartClosedNull:
  Interval[null as DateTime, "Abatement Date"].hasKnownStart() = false

define TestHasKnownStartOpenNull:
  Interval(null as DateTime, "Abatement Date"].hasKnownStart() = false

define TestHasKnownStartMinimum:
  Interval[minimum DateTime, "Abatement Date"].hasKnownStart() = false

define TestHasKnownStartNull:
  (null as Interval<DateTime>).hasKnownStart() = false

// Only the start is tested: an unknown end doesn't make the start unknown
define TestHasKnownStartUnknownEnd:
  Interval["Onset Date", null).hasKnownStart()

define TestHasKnownEnd:
  Interval["Onset Date", "Abatement Date"].hasKnownEnd()

// A closed null end is ongoing, so there is no known end
define TestHasKnownEndClosedNull:
  Interval["Onset Date", null].hasKnownEnd() = false

define TestHasKnownEndOpenNull:
  Interval["Onset Date", null).hasKnownEnd() = false

define TestHasKnownEndMaximum:
  Interval["Onset Date", maximum DateTime].hasKnownEnd() = false

define TestHasKnownEndNull:
  (null as Interval<DateTime>).hasKnownEnd() = false

define TestHasKnownEndUnknownStart:
  Interval(null as DateTime, "Abatement Date"].hasKnownEnd()

/*
 * toValueSet
 */

define "Outpatient Surgery Service URL": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.38'

define TestToValueSet:
  Build.canonical("Outpatient Surgery Service URL").toValueSet().id = "Outpatient Surgery Service URL"
    and Build.canonical("Outpatient Surgery Service URL").toValueSet().version is null

define TestToValueSetVersion:
  Build.canonical("Outpatient Surgery Service URL" + '|20250501').toValueSet().id = "Outpatient Surgery Service URL"
    and Build.canonical("Outpatient Surgery Service URL" + '|20250501').toValueSet().version = '20250501'

define TestToValueSetNull:
  (null as FHIR.canonical).toValueSet() is null

/*
 * toActivityExtent
 * These are case 04 tests, true for any other case.
 */

define "Code Options Extent": "Find ServiceRequest"('sr-code-options').code.toActivityExtent()

define "Versioned Code Options Extent": "Find ServiceRequest"('sr-code-options-version').code.toActivityExtent()

define "Coded Extent": "Find ServiceRequest"('sr-code').code.toActivityExtent()

// A codeOptions extension: the extent is the value set it references
define TestToActivityExtentCodeOptions:
  "Activity Extent Case" implies (
    "Code Options Extent" is System.ValueSet
      and ("Code Options Extent" as System.ValueSet).id = "Outpatient Surgery Service URL"
      and ("Code Options Extent" as System.ValueSet).version is null
  )

define TestToActivityExtentCodeOptionsVersion:
  "Activity Extent Case" implies (
    "Versioned Code Options Extent" is System.ValueSet
      and ("Versioned Code Options Extent" as System.ValueSet).id = "Outpatient Surgery Service URL"
      and ("Versioned Code Options Extent" as System.ValueSet).version = '20250501'
  )

define "Not Done Value Set Extent":
  "Find ServiceNotRequested"('snr-not-done-value-set').code.toActivityExtent()

define "Both Extensions Extent":
  "Find ServiceNotRequested"('snr-code-options-and-not-done-value-set').code.toActivityExtent()

// A US Quality Core notDoneValueSet extension (the negation profiles): the extent is the value set it references
define TestToActivityExtentNotDoneValueSet:
  "Activity Extent Case" implies (
    "Not Done Value Set Extent" is System.ValueSet
      and ("Not Done Value Set Extent" as System.ValueSet).id = "Outpatient Surgery Service URL"
      and ("Not Done Value Set Extent" as System.ValueSet).version is null
  )

// With both extensions, codeOptions is used
define TestToActivityExtentCodeOptionsBeforeNotDoneValueSet:
  "Activity Extent Case" implies (
    "Both Extensions Extent" is System.ValueSet
      and ("Both Extensions Extent" as System.ValueSet).id = 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.143'
  )

// No codeOptions or notDoneValueSet extension: the extent is the CodeableConcept itself
define TestToActivityExtentCodeableConcept:
  "Activity Extent Case" implies (
    "Coded Extent" is FHIR.CodeableConcept
      and ("Coded Extent" as FHIR.CodeableConcept) ~ Code '110468005' from "SNOMEDCT"
  )

define TestToActivityExtentNull:
  (null as FHIR.CodeableConcept).toActivityExtent() is null

/*
 * toDayNumbers, daysInPeriod
 * Days are complete 24-hour periods from the start of the interval.
 */

define "Day Start": @2026-01-01T08:00:00.000Z

define TestToDayNumbers:
  Interval["Day Start", "Day Start" + 60 hours].toDayNumbers() = { 1, 2 }

// A day is complete when exactly 24 hours have elapsed
define TestToDayNumbersExactDays:
  Interval["Day Start", "Day Start" + 72 hours].toDayNumbers() = { 1, 2, 3 }

define TestToDayNumbersJustShortOfDay:
  Interval["Day Start", "Day Start" + 72 hours - 1 millisecond].toDayNumbers() = { 1, 2 }

define TestToDayNumbersOneDay:
  Interval["Day Start", "Day Start" + 24 hours].toDayNumbers() = { 1 }

// Less than 24 hours: an empty list, not null. Two calendar days are touched, but no complete day.
define TestToDayNumbersLessThanADay:
  Interval[@2026-01-01T20:00:00.000Z, @2026-01-02T19:59:59.999Z].toDayNumbers() is not null
    and not exists Interval[@2026-01-01T20:00:00.000Z, @2026-01-02T19:59:59.999Z].toDayNumbers()

define TestToDayNumbersSameStartAndEnd:
  Interval["Day Start", "Day Start"].toDayNumbers() is not null
    and not exists Interval["Day Start", "Day Start"].toDayNumbers()

// An open end excludes the end point, so the last 24 hours aren't complete
define TestToDayNumbersOpenEnd:
  Interval["Day Start", "Day Start" + 48 hours).toDayNumbers() = { 1 }

// Across the start of daylight saving time: 47 hours elapse between the same clock times two days apart
define TestToDayNumbersDaylightSavingStart:
  Interval[@2026-03-07T12:00:00.000-08:00, @2026-03-09T12:00:00.000-07:00].toDayNumbers() = { 1 }

// Across the end of daylight saving time: 49 hours elapse
define TestToDayNumbersDaylightSavingEnd:
  Interval[@2026-10-31T12:00:00.000-07:00, @2026-11-02T12:00:00.000-08:00].toDayNumbers() = { 1, 2 }

define TestToDayNumbersOngoing:
  Interval["Day Start", null].toDayNumbers() is null

define TestToDayNumbersUnknownEnd:
  Interval["Day Start", null).toDayNumbers() is null

define TestToDayNumbersUnknownStart:
  Interval(null as DateTime, "Day Start"].toDayNumbers() is null

define TestToDayNumbersNull:
  (null as Interval<DateTime>).toDayNumbers() is null

define "Days In 60 Hours": Interval["Day Start", "Day Start" + 60 hours].daysInPeriod()

define "Days In 48 Hours": Interval["Day Start", "Day Start" + 48 hours].daysInPeriod()

// Each day is closed at the start and open at the end, so the days meet without overlapping
define TestDaysInPeriod:
  Count("Days In 60 Hours") = 2
    and "Days In 60 Hours"[0].dayIndex = 1
    and "Days In 60 Hours"[0].dayPeriod = Interval["Day Start", "Day Start" + 24 hours)
    and "Days In 60 Hours"[1].dayIndex = 2
    and "Days In 60 Hours"[1].dayPeriod = Interval["Day Start" + 24 hours, "Day Start" + 48 hours)

define TestDaysInPeriodExactDays:
  Count("Days In 48 Hours") = 2
    and "Days In 48 Hours"[1].dayIndex = 2
    and "Days In 48 Hours"[1].dayPeriod = Interval["Day Start" + 24 hours, "Day Start" + 48 hours)

define TestDaysInPeriodLessThanADay:
  Interval["Day Start", "Day Start" + 23 hours].daysInPeriod() is not null
    and not exists Interval["Day Start", "Day Start" + 23 hours].daysInPeriod()

define TestDaysInPeriodOngoing:
  Interval["Day Start", null].daysInPeriod() is null

define TestDaysInPeriodNull:
  (null as Interval<DateTime>).daysInPeriod() is null

/*
 * startOfDay, endOfDay
 * The date is the date of the value in its own timezone offset, and the result keeps the value's precision
 * and offset. `=` is true only when both sides have the same precision (otherwise it is null), so these
 * tests also check the precision. Equality normalizes offsets, so the offset is checked separately.
 */

define TestStartOfDay:
  @2026-01-10T20:30:00.000-05:00.startOfDay() = @2026-01-10T00:00:00.000-05:00

// 22:00 at -05:00 is 03:00 on the next date in UTC: the date is taken in the value's own offset
define TestStartOfDayKeepsOffset:
  @2026-01-10T22:00:00.000-05:00.startOfDay() = @2026-01-10T00:00:00.000-05:00
    and timezoneoffset from @2026-01-10T22:00:00.000-05:00.startOfDay() = -5.0

define TestStartOfDayMinutePrecision:
  @2026-01-10T20:30-05:00.startOfDay() = @2026-01-10T00:00-05:00

define TestStartOfDayHourPrecision:
  @2026-01-10T20-05:00.startOfDay() = @2026-01-10T00-05:00

define TestStartOfDayDayPrecision:
  @2026-01-10T.startOfDay() = @2026-01-10T

define TestStartOfDayMonthPrecision:
  @2026-01T.startOfDay() = @2026-01T

define TestStartOfDayNull:
  (null as DateTime).startOfDay() is null

define TestEndOfDay:
  @2026-01-10T20:30:00.000-05:00.endOfDay() = @2026-01-10T23:59:59.999-05:00

define TestEndOfDayKeepsOffset:
  @2026-01-10T22:00:00.000-05:00.endOfDay() = @2026-01-10T23:59:59.999-05:00
    and timezoneoffset from @2026-01-10T22:00:00.000-05:00.endOfDay() = -5.0

define TestEndOfDayMinutePrecision:
  @2026-01-10T20:30-05:00.endOfDay() = @2026-01-10T23:59-05:00

define TestEndOfDayMonthPrecision:
  @2026-01T.endOfDay() = @2026-01T

define TestEndOfDayNull:
  (null as DateTime).endOfDay() is null

define TestStartAndEndOfDayCoverDate:
  Interval[@2026-01-10T20:30:00.000-05:00.startOfDay(), @2026-01-10T20:30:00.000-05:00.endOfDay()]
    contains @2026-01-10T00:00:00.000-05:00
    and Interval[@2026-01-10T20:30:00.000-05:00.startOfDay(), @2026-01-10T20:30:00.000-05:00.endOfDay()]
      contains @2026-01-10T23:59:59.999-05:00
    and not (
      Interval[@2026-01-10T20:30:00.000-05:00.startOfDay(), @2026-01-10T20:30:00.000-05:00.endOfDay()]
        contains @2026-01-11T00:00:00.000-05:00
    )

/*
 * hospitalDays, hospitalDay, hospitalDayNumber
 * Hospital day 1 is the date the hospitalization starts; each later day starts at midnight, in the
 * timezone offset of the start of the hospitalization. "Hospital Stay" starts on day 1 in the evening
 * and ends on day 4 in the morning.
 */

define "Hospital Stay": Interval[@2026-01-10T20:30:00.000-05:00, @2026-01-13T08:00:00.000-05:00]

// The first day starts at the start of the hospitalization, not at midnight
define TestHospitalDayFirst:
  "Hospital Stay".hospitalDay(1) = Interval[@2026-01-10T20:30:00.000-05:00, @2026-01-11T00:00:00.000-05:00)

define TestHospitalDay:
  "Hospital Stay".hospitalDay(2) = Interval[@2026-01-11T00:00:00.000-05:00, @2026-01-12T00:00:00.000-05:00)

// The last day ends at the end of the hospitalization, inclusive
define TestHospitalDayLast:
  "Hospital Stay".hospitalDay(4) = Interval[@2026-01-13T00:00:00.000-05:00, @2026-01-13T08:00:00.000-05:00]

define TestHospitalDayAfterEnd:
  "Hospital Stay".hospitalDay(5) is null

// Day 0 is the date before the hospitalization starts, so it doesn't overlap the hospitalization
define TestHospitalDayZero:
  "Hospital Stay".hospitalDay(0) is null

// Day 0 is null even when the hospitalization starts at midnight, where day 0 ends
define TestHospitalDayZeroStartAtMidnight:
  Interval[@2026-01-10T00:00:00.000-05:00, @2026-01-13T08:00:00.000-05:00].hospitalDay(0) is null
    and Interval[@2026-01-10T00:00:00.000-05:00, @2026-01-13T08:00:00.000-05:00].hospitalDay(1)
      = Interval[@2026-01-10T00:00:00.000-05:00, @2026-01-11T00:00:00.000-05:00)

define TestHospitalDayNegative:
  "Hospital Stay".hospitalDay(-1) is null

// Consecutive days meet without overlapping
define TestHospitalDaysMeet:
  "Hospital Stay".hospitalDay(1) meets before "Hospital Stay".hospitalDay(2)
    and "Hospital Stay".hospitalDay(3) meets before "Hospital Stay".hospitalDay(4)

// A hospitalization that ends at midnight has a last day of a single point
define TestHospitalDayEndsAtMidnight:
  Interval[@2026-01-10T20:30:00.000-05:00, @2026-01-12T00:00:00.000-05:00].hospitalDay(3)
    = Interval[@2026-01-12T00:00:00.000-05:00, @2026-01-12T00:00:00.000-05:00]

define TestHospitalDayOngoing:
  Interval[@2026-01-10T20:30:00.000-05:00, null].hospitalDay(2)
    = Interval[@2026-01-11T00:00:00.000-05:00, @2026-01-12T00:00:00.000-05:00)

define TestHospitalDayMinutePrecision:
  Interval[@2026-01-10T20:30-05:00, @2026-01-13T08:00-05:00].hospitalDay(2)
    = Interval[@2026-01-11T00:00-05:00, @2026-01-12T00:00-05:00)

// Across the start of daylight saving time, days stay in the offset of the start of the hospitalization
define TestHospitalDayDaylightSavingStart:
  Interval[@2026-03-07T20:00:00.000-05:00, @2026-03-10T08:00:00.000-04:00].hospitalDay(3)
    = Interval[@2026-03-09T00:00:00.000-05:00, @2026-03-10T00:00:00.000-05:00)

define TestHospitalDayNull:
  (null as Interval<DateTime>).hospitalDay(1) is null

define TestHospitalDays:
  "Hospital Stay".hospitalDays(1, 2) = Interval[@2026-01-10T20:30:00.000-05:00, @2026-01-12T00:00:00.000-05:00)

// A null ending day is through the end of the hospitalization
define TestHospitalDaysThroughEnd:
  "Hospital Stay".hospitalDays(2, null) = Interval[@2026-01-11T00:00:00.000-05:00, @2026-01-13T08:00:00.000-05:00]

define TestHospitalDaysPastEnd:
  "Hospital Stay".hospitalDays(2, 10) = Interval[@2026-01-11T00:00:00.000-05:00, @2026-01-13T08:00:00.000-05:00]

define TestHospitalDaysAfterEnd:
  "Hospital Stay".hospitalDays(5, 6) is null

define TestHospitalDaysReversed:
  "Hospital Stay".hospitalDays(3, 2) is null
    and "Hospital Stay".hospitalDays(4, 1) is null

// Days that end before the hospitalization starts don't overlap it
define TestHospitalDaysBeforeStart:
  "Hospital Stay".hospitalDays(-2, 0) is null

// A range that starts before day 1 starts at the start of the hospitalization
define TestHospitalDaysFromBeforeStart:
  "Hospital Stay".hospitalDays(0, 1) = Interval[@2026-01-10T20:30:00.000-05:00, @2026-01-11T00:00:00.000-05:00)

// A null starting day is from the start of the hospitalization
define TestHospitalDaysFromStart:
  "Hospital Stay".hospitalDays(null, 2) = Interval[@2026-01-10T20:30:00.000-05:00, @2026-01-12T00:00:00.000-05:00)

define TestHospitalDaysWholeHospitalization:
  "Hospital Stay".hospitalDays(null, null) = "Hospital Stay"

define TestHospitalDaysOngoingThroughEnd:
  start of Interval[@2026-01-10T20:30:00.000-05:00, null].hospitalDays(2, null) = @2026-01-11T00:00:00.000-05:00
    and Interval[@2026-01-10T20:30:00.000-05:00, null].hospitalDays(2, null) contains @2100-01-01T00:00:00.000Z

define TestHospitalDaysNull:
  (null as Interval<DateTime>).hospitalDays(1, 2) is null

// An unknown start (an open null boundary, as FHIRHelpers gives for a Period with no start) has no hospital days
define TestHospitalDaysUnknownStart:
  Interval(null as DateTime, @2026-01-13T08:00:00.000-05:00].hospitalDay(1) is null
    and Interval(null as DateTime, @2026-01-13T08:00:00.000-05:00].hospitalDays(null, null) is null

// A closed null start is the minimum DateTime, which hasKnownStart() also treats as no starting boundary
define TestHospitalDaysClosedNullStart:
  Interval[null as DateTime, @2026-01-13T08:00:00.000-05:00].hospitalDay(1) is null
    and Interval[null as DateTime, @2026-01-13T08:00:00.000-05:00].hospitalDays(2, null) is null

define TestHospitalDaysMinimumStart:
  Interval[minimum DateTime, @2026-01-13T08:00:00.000-05:00].hospitalDay(1) is null

define TestHospitalDayNumber:
  "Hospital Stay".hospitalDayNumber(@2026-01-10T23:59:59.999-05:00) = 1
    and "Hospital Stay".hospitalDayNumber(@2026-01-11T00:00:00.000-05:00) = 2

// The number of hospital days is the day number of the end of the hospitalization
define TestHospitalDayNumberEnd:
  "Hospital Stay".hospitalDayNumber(end of "Hospital Stay") = 4

define TestHospitalDayNumberBeforeStart:
  "Hospital Stay".hospitalDayNumber(@2026-01-09T12:00:00.000-05:00) = 0

// In the same offset as the start, the day numbered by hospitalDayNumber() contains the date time
define TestHospitalDayNumberAgreesWithHospitalDay:
  "Hospital Stay".hospitalDay("Hospital Stay".hospitalDayNumber(@2026-01-12T15:00:00.000-05:00))
    contains @2026-01-12T15:00:00.000-05:00

define TestHospitalDayNumberNull:
  "Hospital Stay".hospitalDayNumber(null) is null
    and (null as Interval<DateTime>).hospitalDayNumber(@2026-01-11T00:00:00.000-05:00) is null

/*
 * prevalencePeriod(Condition)
 * These are case 03 tests, true for any other case. Data that doesn't conform to the profiles isn't
 * tested, since the retrieve is expected to return conforming data: an active condition with an
 * abatement (con-4), or a clinical status from another code system (a required binding).
 */

define TestConditionPrevalencePeriodActive:
  "Periods Case" implies "Is Ongoing From"("Find Condition"('cond-active').prevalencePeriod(), "Onset Date")

define TestConditionPrevalencePeriodRecurrence:
  "Periods Case" implies "Is Ongoing From"("Find Condition"('cond-recurrence').prevalencePeriod(), "Onset Date")

define TestConditionPrevalencePeriodRelapse:
  "Periods Case" implies "Is Ongoing From"("Find Condition"('cond-relapse').prevalencePeriod(), "Onset Date")

define TestConditionPrevalencePeriodResolved:
  "Periods Case" implies
    "Find Condition"('cond-resolved').prevalencePeriod() = Interval["Onset Date", "Abatement Date"]

define TestConditionPrevalencePeriodInactive:
  "Periods Case" implies
    "Find Condition"('cond-inactive').prevalencePeriod() = Interval["Onset Date", "Abatement Date"]

// Period-valued onset and abatement contribute their start and end respectively
define TestConditionPrevalencePeriodPeriods:
  "Periods Case" implies
    "Find Condition"('cond-resolved-periods').prevalencePeriod() = Interval["Onset Date", "Abatement Date"]

define TestConditionPrevalencePeriodResolvedUnknownAbatement:
  "Periods Case" implies
    "Has Unknown End From"("Find Condition"('cond-resolved-no-abatement').prevalencePeriod(), "Onset Date")

// With no clinical status the condition isn't active (and has no abatement: con-4 allows one only with
// an inactive, resolved or remission status)
define TestConditionPrevalencePeriodNoClinicalStatus:
  "Periods Case" implies
    "Has Unknown End From"("Find Condition"('cond-no-status').prevalencePeriod(), "Onset Date")

// The prevalence period starts at onset only; the asserted and recorded dates are not used, so with no
// onset the start is unknown
define TestConditionPrevalencePeriodOnsetOnly:
  "Periods Case" implies
    "Has Unknown Start To"("Find Condition"('cond-resolved-asserted').prevalencePeriod(), "Abatement Date")

// An onset Range starts at the patient's age at its low value (born 1970-01-01, 50 years)
define TestConditionPrevalencePeriodOnsetRange:
  "Periods Case" implies
    start of "Find Condition"('cond-resolved-onset-range').prevalencePeriod() = DateTime(2020, 1, 1)

// An onset Range with no low value says only that the onset was at or before the high age: the start is unknown
define TestConditionPrevalencePeriodOnsetRangeNoLow:
  "Periods Case" implies
    "Has Unknown Start To"("Find Condition"('cond-resolved-onset-range-high').prevalencePeriod(), "Abatement Date")

/*
 * relevantDate(Condition)
 */

define TestConditionRelevantDateOnset:
  "Periods Case" implies "Find Condition"('cond-active-all-dates').relevantDate() = "Onset Date"

define TestConditionRelevantDateOnsetPeriod:
  "Periods Case" implies "Find Condition"('cond-active-onset-period').relevantDate() = "Onset Date"

define TestConditionRelevantDateAsserted:
  "Periods Case" implies "Find Condition"('cond-active-asserted').relevantDate() = "Asserted Date"

define TestConditionRelevantDateRecorded:
  "Periods Case" implies "Find Condition"('cond-active-recorded').relevantDate() = "Recorded Date"

define TestConditionRelevantDateNone:
  "Periods Case" implies "Find Condition"('cond-active-no-dates').relevantDate() is null

// An onset Range with no low value is no onset date, so the asserted date is used
define TestConditionRelevantDateOnsetRangeNoLow:
  "Periods Case" implies "Find Condition"('cond-resolved-onset-range-high').relevantDate() = "Asserted Date"

/*
 * relevantPeriod(Condition)
 */

define TestConditionRelevantPeriodActive:
  "Periods Case" implies "Is Ongoing From"("Find Condition"('cond-active').relevantPeriod(), "Onset Date")

define TestConditionRelevantPeriodActiveFromRecorded:
  "Periods Case" implies
    "Is Ongoing From"("Find Condition"('cond-active-recorded').relevantPeriod(), "Recorded Date")

define TestConditionRelevantPeriodResolved:
  "Periods Case" implies
    "Find Condition"('cond-resolved-asserted').relevantPeriod() = Interval["Asserted Date", "Abatement Date"]

define TestConditionRelevantPeriodAbatementPeriod:
  "Periods Case" implies
    "Find Condition"('cond-resolved-abatement-period').relevantPeriod() = Interval["Onset Date", "Abatement Date"]

define TestConditionRelevantPeriodResolvedUnknownAbatement:
  "Periods Case" implies
    "Has Unknown End From"("Find Condition"('cond-resolved-no-abatement').relevantPeriod(), "Onset Date")

define TestConditionRelevantPeriodNoDates:
  "Periods Case" implies
    "Has Unknown Start To"("Find Condition"('cond-resolved-abatement-only').relevantPeriod(), "Abatement Date")

define TestConditionRelevantPeriodOnsetRangeNoLow:
  "Periods Case" implies
    "Find Condition"('cond-resolved-onset-range-high').relevantPeriod() = Interval["Asserted Date", "Abatement Date"]

// An active condition with no onset is present from the beginning of time
define TestConditionPrevalencePeriodActiveNoOnset:
  "Periods Case" implies
    "Is Ongoing From Beginning"("Find Condition"('cond-active-asserted').prevalencePeriod())
      and "Is Ongoing From Beginning"("Find Condition"('cond-active-no-dates').prevalencePeriod())

// ... and with no relevant date either
define TestConditionRelevantPeriodActiveNoDates:
  "Periods Case" implies
    "Is Ongoing From Beginning"("Find Condition"('cond-active-no-dates').relevantPeriod())

/*
 * prevalencePeriod(AllergyIntolerance)
 * Case 03 tests, like the Condition ones. AllergyIntolerance has no abatement element; FHIRCommon reads
 * it from the allergyintolerance-abatement extension.
 */

define TestAllergyPrevalencePeriodActive:
  "Periods Case" implies "Is Ongoing From"("Find AllergyIntolerance"('ai-active').prevalencePeriod(), "Onset Date")

// An active allergy is ongoing even if it has an abatement. FHIRCommon 2.0.0's prevalenceInterval()
// ends at the abatement instead (FHIR-59708).
define TestAllergyPrevalencePeriodActiveIgnoresAbatement:
  "Periods Case" implies
    "Is Ongoing From"("Find AllergyIntolerance"('ai-active-abated').prevalencePeriod(), "Onset Date")

define TestAllergyPrevalencePeriodResolved:
  "Periods Case" implies
    "Find AllergyIntolerance"('ai-resolved').prevalencePeriod() = Interval["Onset Date", "Abatement Date"]

define TestAllergyPrevalencePeriodInactive:
  "Periods Case" implies
    "Find AllergyIntolerance"('ai-inactive').prevalencePeriod() = Interval["Onset Date", "Abatement Date"]

define TestAllergyPrevalencePeriodPeriods:
  "Periods Case" implies
    "Find AllergyIntolerance"('ai-resolved-periods').prevalencePeriod() = Interval["Onset Date", "Abatement Date"]

define TestAllergyPrevalencePeriodResolvedUnknownAbatement:
  "Periods Case" implies
    "Has Unknown End From"("Find AllergyIntolerance"('ai-resolved-no-abatement').prevalencePeriod(), "Onset Date")

define TestAllergyPrevalencePeriodOnsetOnly:
  "Periods Case" implies
    "Has Unknown Start To"("Find AllergyIntolerance"('ai-resolved-asserted').prevalencePeriod(), "Abatement Date")

define TestAllergyPrevalencePeriodOnsetRangeNoLow:
  "Periods Case" implies
    "Has Unknown Start To"("Find AllergyIntolerance"('ai-resolved-onset-range-high').prevalencePeriod(), "Abatement Date")

/*
 * relevantDate(AllergyIntolerance)
 */

define TestAllergyRelevantDateOnset:
  "Periods Case" implies "Find AllergyIntolerance"('ai-active-all-dates').relevantDate() = "Onset Date"

define TestAllergyRelevantDateOnsetPeriod:
  "Periods Case" implies "Find AllergyIntolerance"('ai-active-onset-period').relevantDate() = "Onset Date"

define TestAllergyRelevantDateAsserted:
  "Periods Case" implies "Find AllergyIntolerance"('ai-active-asserted').relevantDate() = "Asserted Date"

define TestAllergyRelevantDateRecorded:
  "Periods Case" implies "Find AllergyIntolerance"('ai-active-recorded').relevantDate() = "Recorded Date"

define TestAllergyRelevantDateNone:
  "Periods Case" implies "Find AllergyIntolerance"('ai-active-no-dates').relevantDate() is null

define TestAllergyRelevantDateOnsetRangeNoLow:
  "Periods Case" implies "Find AllergyIntolerance"('ai-resolved-onset-range-high').relevantDate() = "Asserted Date"

/*
 * relevantPeriod(AllergyIntolerance)
 */

define TestAllergyRelevantPeriodActive:
  "Periods Case" implies
    "Is Ongoing From"("Find AllergyIntolerance"('ai-active-abated').relevantPeriod(), "Onset Date")

define TestAllergyRelevantPeriodActiveFromRecorded:
  "Periods Case" implies
    "Is Ongoing From"("Find AllergyIntolerance"('ai-active-recorded').relevantPeriod(), "Recorded Date")

define TestAllergyRelevantPeriodResolved:
  "Periods Case" implies
    "Find AllergyIntolerance"('ai-resolved-asserted').relevantPeriod() = Interval["Asserted Date", "Abatement Date"]

define TestAllergyRelevantPeriodResolvedUnknownAbatement:
  "Periods Case" implies
    "Has Unknown End From"("Find AllergyIntolerance"('ai-resolved-no-abatement').relevantPeriod(), "Onset Date")

// An active allergy with no onset is present from the beginning of time
define TestAllergyPrevalencePeriodActiveNoOnset:
  "Periods Case" implies
    "Is Ongoing From Beginning"("Find AllergyIntolerance"('ai-active-asserted').prevalencePeriod())
      and "Is Ongoing From Beginning"("Find AllergyIntolerance"('ai-active-no-dates').prevalencePeriod())

// ... and with no relevant date either
define TestAllergyRelevantPeriodActiveNoDates:
  "Periods Case" implies
    "Is Ongoing From Beginning"("Find AllergyIntolerance"('ai-active-no-dates').relevantPeriod())

/*
 * Terminology
 * These check the CQMConcepts code declarations against independently declared values, and that a
 * known member is in each CQMConcepts value set. The value set tests require expansions.
 */

define TestOxygenSaturationCodes:
  CQMConcepts."Oxygen Saturation in Arterial Blood by Pulse Oximetry" ~ Code '59408-5' from "LOINC"
    and CQMConcepts."Oxygen Saturation in Arterial Blood" ~ Code '2708-6' from "LOINC"
    and CQMConcepts."Inhaled Oxygen Flow Rate" ~ Code '3151-8' from "LOINC"
    and CQMConcepts."Inhaled Oxygen Concentration" ~ Code '3150-0' from "LOINC"
    and CQMConcepts."History of Occupation Industry" ~ Code '86188-0' from "LOINC"

define TestEmergencyCodes:
  CQMConcepts."EMER" ~ Code 'EMER' from "ActCode"
    and CQMConcepts."Emergency room" ~ Code 'ER' from "RoleCode"
    and CQMConcepts."Emergency trauma unit" ~ Code 'ETU' from "RoleCode"

define TestEmergencyDepartmentVisitValueSet:
  "Emergency department patient visit" in CQMConcepts."Emergency Department Visit"

define TestEncounterInpatientValueSet:
  "Hospital admission" in CQMConcepts."Encounter Inpatient"

define TestObservationServicesValueSet:
  "Admission to observation unit" in CQMConcepts."Observation Services"

define TestOutpatientSurgeryServiceValueSet:
  "Ambulatory surgery" in CQMConcepts."Outpatient Surgery Service"

define TestIntensiveCareUnitValueSet:
  "Medical Critical Care" in CQMConcepts."Intensive Care Unit"

define TestValueSetsExcludeOtherVisits:
  not ("Hospital admission" in CQMConcepts."Emergency Department Visit")
    and not ("Emergency department patient visit" in CQMConcepts."Encounter Inpatient")

/*
 * TESTING SUPPORT retrieves
 * These run over the patient data in input/tests/CQMConceptsTests/. Case 01 has one encounter typed
 * with a member code of each value set, plus an encounter for check up (checkup-01), which is in none
 * of them, so each retrieve must return exactly its own encounter. Case 02 has no encounters.
 */

define TestSupportEmergencyDepartmentVisit:
  case "Case"
    when '01-Value-Set-Encounters' then
      "HasEncounterKeys"(CQMConcepts."TESTING SUPPORT: Emergency Department Visit", { 'ed-01' })
    when '02-No-Encounters' then not exists CQMConcepts."TESTING SUPPORT: Emergency Department Visit"
    else true
  end

define TestSupportEncounterInpatient:
  case "Case"
    when '01-Value-Set-Encounters' then
      "HasEncounterKeys"(CQMConcepts."TESTING SUPPORT: Encounter Inpatient", { 'inp-01' })
    when '02-No-Encounters' then not exists CQMConcepts."TESTING SUPPORT: Encounter Inpatient"
    else true
  end

define TestSupportIntensiveCareUnit:
  case "Case"
    when '01-Value-Set-Encounters' then
      "HasEncounterKeys"(CQMConcepts."TESTING SUPPORT: Intensive Care Unit", { 'icu-01' })
    when '02-No-Encounters' then not exists CQMConcepts."TESTING SUPPORT: Intensive Care Unit"
    else true
  end

define TestSupportObservationServices:
  case "Case"
    when '01-Value-Set-Encounters' then
      "HasEncounterKeys"(CQMConcepts."TESTING SUPPORT: Observation Services", { 'obs-01' })
    when '02-No-Encounters' then not exists CQMConcepts."TESTING SUPPORT: Observation Services"
    else true
  end

define TestSupportOutpatientSurgeryService:
  case "Case"
    when '01-Value-Set-Encounters' then
      "HasEncounterKeys"(CQMConcepts."TESTING SUPPORT: Outpatient Surgery Service", { 'surg-01' })
    when '02-No-Encounters' then not exists CQMConcepts."TESTING SUPPORT: Outpatient Surgery Service"
    else true
  end

// Invariant: an encounter whose type is in none of the value sets is returned by none of the retrieves
define TestSupportExcludesOtherEncounters:
  not exists (
    (
      CQMConcepts."TESTING SUPPORT: Emergency Department Visit"
        union CQMConcepts."TESTING SUPPORT: Encounter Inpatient"
        union CQMConcepts."TESTING SUPPORT: Intensive Care Unit"
        union CQMConcepts."TESTING SUPPORT: Observation Services"
        union CQMConcepts."TESTING SUPPORT: Outpatient Surgery Service"
    ) E
      where "EncounterKey"(E) = 'checkup-01'
  )

/*
 * Profiled inputs
 * These run the functions over retrieved US Quality Core resources, so they check that the FHIR-typed
 * overloads resolve for profiled types. They are invariants over whatever patient data is loaded, and
 * are vacuously true with no data.
 */

/*
Codesystem not available in MADiE (see above)
define TestProfiledCarePlanHasCategory:
  AllTrue([USQualityCore.CarePlan] C return C.hasCategory("Assess and Plan"))

define TestProfiledDiagnosticReportLabHasCategory:
  AllTrue([USQualityCore.DiagnosticReportLab] R return R.hasCategory("Laboratory"))
*/

define TestProfiledServiceRequestHasCategory:
  AllTrue([USQualityCore.ServiceRequest] S return S.hasCategory("Laboratory procedure") is not null)

define TestProfiledOrganizationNpi:
  AllTrue([USQualityCore.Organization] O return Count(O.npi()) <= Count(O.identifier))

define TestProfiledPractitionerNpi:
  AllTrue([USQualityCore.Practitioner] P return Count(P.npi()) <= Count(P.identifier))

// Period() always returns an interval, even when every input is null: an interval with null boundaries
// (e.g. Interval[null, null] for an active resource with no start date) is not null. Java engines before
// 5.9.0 evaluate an interval whose boundaries are both null to null instead, so these fail there for an
// active resource with no start date (case 03's `cond-active-no-dates`, `cond-active-asserted`, ...)
// (https://github.com/cqframework/clinical_quality_language/issues/1850). Engine 5.9.0 and cql-execution
// (MADiE) return an interval.
define TestProfiledConditionPeriods:
  AllTrue([USQualityCore.ConditionProblemsHealthConcerns] C
    return C.prevalencePeriod() is not null and C.relevantPeriod() is not null
  )
    and AllTrue([USQualityCore.ConditionEncounterDiagnosis] C
      return C.prevalencePeriod() is not null and C.relevantPeriod() is not null
    )

define TestProfiledAllergyIntolerancePeriods:
  AllTrue([USQualityCore.AllergyIntolerance] A
    return A.prevalencePeriod() is not null and A.relevantPeriod() is not null
  )

/*
 * Combined result
 */

// True only if every test in this library is true, for use as the population criteria of a Cohort
// measure. It uses `and` rather than AllTrue(), which ignores nulls, so that a null test fails it.
// It must list each Test define; .claude/skills/cql/check_results.py checks this.
define _Passed:
  TestToDateInterval
    and TestToDateIntervalSameDay
    and TestToDateIntervalEndOfDayBoundaries
    and TestToDateIntervalLeapDay
    and TestToDateIntervalIsClosed
    and TestToDateIntervalOpenBoundariesAtDayEdge
    and TestToDateIntervalKeepsLocalDate
    and TestToDateIntervalNullEnd
    and TestToDateIntervalUnknownStart
    and TestToDateIntervalUnknownStartAndEnd
    and TestToDateIntervalUnknownEnd
    and TestToDateIntervalNull
    and TestLengthInDays
    and TestLengthInDaysSameDay
    and TestLengthInDaysCrossesMidnight
    and TestLengthInDaysNearlyTwoDays
    and TestLengthInDaysLeapYear
    and TestLengthInDaysNonLeapYear
    and TestLengthInDaysYearBoundary
    and TestLengthInDaysOpenEndAtMidnight
    and TestLengthInDaysNullEnd
    and TestLengthInDaysUnknownEnd
    and TestLengthInDaysNull
    // CodeSystem not available in MADiE (see above)
    //and TestCarePlanHasCategory
    //and TestCarePlanHasCategoryAmongSeveral
    //and TestCarePlanHasCategoryWrongCode
    //and TestCarePlanHasCategoryWrongSystem
    //and TestCarePlanHasCategoryNoCategories
    //and TestCarePlanHasCategoryNullCategory
    //and TestDiagnosticReportHasCategory
    //and TestDiagnosticReportHasCategoryMatchesAnyCoding
    //and TestDiagnosticReportHasCategoryAmongSeveral
    //and TestDiagnosticReportHasCategoryWrongCode
    //and TestDiagnosticReportHasCategoryWrongSystem
    // Excluded: this test fails because of an engine issue, not a CQMConcepts defect (the engine compares
    // codes case-insensitively, regardless of the case sensitivity the code system declares; see the
    // comment on the test). Restore it here once the engine is fixed and the test passes.
    // and TestDiagnosticReportHasCategoryCodeCase
    //and TestDiagnosticReportHasCategoryNoCategories
    //and TestDiagnosticReportHasCategoryEmptyCategory
    and TestServiceRequestHasCategory
    and TestServiceRequestHasCategoryIgnoresDisplay
    and TestServiceRequestHasCategoryAmongSeveral
    and TestServiceRequestHasCategoryWrongCode
    and TestServiceRequestHasCategoryNoCategories
    and TestFlowRate
    and TestFlowRateValue
    and TestFlowRateMissing
    and TestFlowRateNoComponents
    and TestFlowRateWrongSystem
    and TestConcentration
    and TestConcentrationValue
    and TestConcentrationMissing
    and TestConcentrationNoComponents
    and TestFlowRateNotPulseOximetry
    and TestIndustry
    and TestIndustryValue
    and TestIndustryMissing
    and TestIndustryNoComponents
    and TestIsPulseOximetry
    and TestIsPulseOximetryCodingOrder
    and TestIsPulseOximetryWithAdditionalCoding
    and TestIsPulseOximetryPulseOxOnly
    and TestIsPulseOximetryO2SatOnly
    and TestIsPulseOximetryOtherCode
    and TestIsPulseOximetryWrongSystem
    and TestIsPulseOximetryNoCodings
    and TestOrganizationNpi
    and TestOrganizationClia
    and TestOrganizationNaic
    and TestOrganizationCcn
    and TestOrganizationEin
    and TestOrganizationIdentifiersNone
    and TestOrganizationIdentifiersOtherSystemOnly
    and TestOrganizationNpiSystemIsExact
    and TestOrganizationIdentifierWithoutSystem
    and TestPractitionerNpi
    and TestPractitionerEin
    and TestPractitionerIdentifiersNone
    and TestPractitionerNpiExcludesOtherSystems
    and TestPeriodActive
    and TestPeriodActiveIgnoresEnd
    and TestPeriodInactive
    and TestPeriodInactiveIsClosed
    and TestPeriodInactiveUnknownEnd
    and TestPeriodNullIsActive
    and TestPeriodNullIsActiveUnknownEnd
    and TestPeriodNullStart
    and TestPeriodStartAfterEnd
    and TestPeriodStartOrderUncertain
    and TestPeriodActiveNullStart
    and TestPeriodActiveNullStartIgnoresEnd
    // Excluded: TestPeriodActiveNullStartBoundaries passes in the Java engine (5.9.0), but not in
    // cql-execution (MADiE): cql-execution 3.3.2 returns null for the end of an interval whose boundaries
    // are both null, rather than the maximum DateTime for a closed null end.
    // and TestPeriodActiveNullStartBoundaries
    and TestPeriodInactiveNullStartUnknownEnd
    and TestPeriodFHIR
    and TestPeriodFHIRSameStartAndEnd
    and TestPeriodFHIRNoEnd
    and TestPeriodFHIRNullStart
    and TestPeriodFHIRStartAfterEnd
    and TestPeriodFHIRStartOrderUncertain
    and TestPeriodFHIRNullStartAndEnd
    and TestKnownStart
    and TestKnownStartClosedNull
    and TestKnownStartOpenNull
    and TestKnownStartNull
    and TestHasKnownStart
    and TestHasKnownStartClosedNull
    and TestHasKnownStartOpenNull
    and TestHasKnownStartMinimum
    and TestHasKnownStartNull
    and TestHasKnownStartUnknownEnd
    and TestHasKnownEnd
    and TestHasKnownEndClosedNull
    and TestHasKnownEndOpenNull
    and TestHasKnownEndMaximum
    and TestHasKnownEndNull
    and TestHasKnownEndUnknownStart
    and TestToValueSet
    and TestToValueSetVersion
    and TestToValueSetNull
    and TestToActivityExtentCodeOptions
    and TestToActivityExtentCodeOptionsVersion
    and TestToActivityExtentNotDoneValueSet
    and TestToActivityExtentCodeOptionsBeforeNotDoneValueSet
    and TestToActivityExtentCodeableConcept
    and TestToActivityExtentNull
    and TestToDayNumbers
    and TestToDayNumbersExactDays
    and TestToDayNumbersJustShortOfDay
    and TestToDayNumbersOneDay
    and TestToDayNumbersLessThanADay
    and TestToDayNumbersSameStartAndEnd
    and TestToDayNumbersOpenEnd
    and TestToDayNumbersDaylightSavingStart
    and TestToDayNumbersDaylightSavingEnd
    and TestToDayNumbersOngoing
    and TestToDayNumbersUnknownEnd
    and TestToDayNumbersUnknownStart
    and TestToDayNumbersNull
    and TestDaysInPeriod
    and TestDaysInPeriodExactDays
    and TestDaysInPeriodLessThanADay
    and TestDaysInPeriodOngoing
    and TestDaysInPeriodNull
    and TestStartOfDay
    and TestStartOfDayKeepsOffset
    and TestStartOfDayMinutePrecision
    and TestStartOfDayHourPrecision
    and TestStartOfDayDayPrecision
    and TestStartOfDayMonthPrecision
    and TestStartOfDayNull
    and TestEndOfDay
    and TestEndOfDayKeepsOffset
    and TestEndOfDayMinutePrecision
    and TestEndOfDayMonthPrecision
    and TestEndOfDayNull
    and TestStartAndEndOfDayCoverDate
    and TestHospitalDayFirst
    and TestHospitalDay
    and TestHospitalDayLast
    and TestHospitalDayAfterEnd
    and TestHospitalDayZero
    and TestHospitalDayZeroStartAtMidnight
    and TestHospitalDayNegative
    and TestHospitalDaysMeet
    and TestHospitalDayEndsAtMidnight
    and TestHospitalDayOngoing
    and TestHospitalDayMinutePrecision
    and TestHospitalDayDaylightSavingStart
    and TestHospitalDayNull
    and TestHospitalDays
    and TestHospitalDaysThroughEnd
    and TestHospitalDaysPastEnd
    and TestHospitalDaysAfterEnd
    and TestHospitalDaysReversed
    and TestHospitalDaysBeforeStart
    and TestHospitalDaysFromBeforeStart
    and TestHospitalDaysFromStart
    and TestHospitalDaysWholeHospitalization
    and TestHospitalDaysOngoingThroughEnd
    and TestHospitalDaysNull
    and TestHospitalDaysUnknownStart
    and TestHospitalDaysClosedNullStart
    and TestHospitalDaysMinimumStart
    and TestHospitalDayNumber
    and TestHospitalDayNumberEnd
    and TestHospitalDayNumberBeforeStart
    and TestHospitalDayNumberAgreesWithHospitalDay
    and TestHospitalDayNumberNull
    and TestConditionPrevalencePeriodActive
    and TestConditionPrevalencePeriodRecurrence
    and TestConditionPrevalencePeriodRelapse
    and TestConditionPrevalencePeriodResolved
    and TestConditionPrevalencePeriodInactive
    and TestConditionPrevalencePeriodPeriods
    and TestConditionPrevalencePeriodResolvedUnknownAbatement
    and TestConditionPrevalencePeriodNoClinicalStatus
    and TestConditionPrevalencePeriodOnsetOnly
    and TestConditionPrevalencePeriodOnsetRange
    and TestConditionPrevalencePeriodOnsetRangeNoLow
    and TestConditionRelevantDateOnset
    and TestConditionRelevantDateOnsetPeriod
    and TestConditionRelevantDateAsserted
    and TestConditionRelevantDateRecorded
    and TestConditionRelevantDateNone
    and TestConditionRelevantDateOnsetRangeNoLow
    and TestConditionRelevantPeriodActive
    and TestConditionRelevantPeriodActiveFromRecorded
    and TestConditionRelevantPeriodResolved
    and TestConditionRelevantPeriodAbatementPeriod
    and TestConditionRelevantPeriodResolvedUnknownAbatement
    and TestConditionRelevantPeriodNoDates
    and TestConditionRelevantPeriodOnsetRangeNoLow
    and TestConditionPrevalencePeriodActiveNoOnset
    and TestConditionRelevantPeriodActiveNoDates
    and TestAllergyPrevalencePeriodActive
    and TestAllergyPrevalencePeriodActiveIgnoresAbatement
    and TestAllergyPrevalencePeriodResolved
    and TestAllergyPrevalencePeriodInactive
    and TestAllergyPrevalencePeriodPeriods
    and TestAllergyPrevalencePeriodResolvedUnknownAbatement
    and TestAllergyPrevalencePeriodOnsetOnly
    and TestAllergyPrevalencePeriodOnsetRangeNoLow
    and TestAllergyRelevantDateOnset
    and TestAllergyRelevantDateOnsetPeriod
    and TestAllergyRelevantDateAsserted
    and TestAllergyRelevantDateRecorded
    and TestAllergyRelevantDateNone
    and TestAllergyRelevantDateOnsetRangeNoLow
    and TestAllergyRelevantPeriodActive
    and TestAllergyRelevantPeriodActiveFromRecorded
    and TestAllergyRelevantPeriodResolved
    and TestAllergyRelevantPeriodResolvedUnknownAbatement
    and TestAllergyPrevalencePeriodActiveNoOnset
    and TestAllergyRelevantPeriodActiveNoDates
    and TestOxygenSaturationCodes
    and TestEmergencyCodes
    and TestEmergencyDepartmentVisitValueSet
    and TestEncounterInpatientValueSet
    and TestObservationServicesValueSet
    and TestOutpatientSurgeryServiceValueSet
    and TestIntensiveCareUnitValueSet
    and TestValueSetsExcludeOtherVisits
    and TestSupportEmergencyDepartmentVisit
    and TestSupportEncounterInpatient
    and TestSupportIntensiveCareUnit
    and TestSupportObservationServices
    and TestSupportOutpatientSurgeryService
    and TestSupportExcludesOtherEncounters
    // CodeSystem not available in MADiE (see above)
    //and TestProfiledCarePlanHasCategory
    //and TestProfiledDiagnosticReportLabHasCategory
    and TestProfiledServiceRequestHasCategory
    and TestProfiledOrganizationNpi
    and TestProfiledPractitionerNpi
    and TestProfiledConditionPeriods
    and TestProfiledAllergyIntolerancePeriods
