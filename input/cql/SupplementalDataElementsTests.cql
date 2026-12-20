/*
@description: Tests for the SupplementalDataElements library
@comment: Each test expression is named `Test...` and evaluates to `true` when the test passes.

The test data is in `input/tests/SupplementalDataElementsTests/<patient id>/`, one folder per patient.
Patient ids are GUIDs, as MADiE expects, so each case is identified by its label, the patient's given
name (e.g. `01-Male-Single-Race`). See the README there for what each case contains. Every expression is
evaluated once per case, so tests list the expected result for each case they cover, and are `true` for
any other case. So every test must be `true` on every case: `false` or `null` is a failure.

Codings are compared as `system|code` strings, so each assertion checks the code system as well as the
code, and doesn't depend on how an engine compares FHIR Codings. The Coverages in the data have a
`type` with a single coding, so each "SDE Payer" entry is found by its type code.

Each definition is tested for:
* "SDE Ethnicity": the OMB category and the detailed ethnicities as the codings, and the text; with no
  OMB category (case 03); and null with no ethnicity extension (case 04),
* "SDE Race": the OMB categories and the detailed races as the codings, and the text; with text only
  (case 03); and null with no race extension (case 04),
* "SDE Sex": Male (finding) and Female (finding) from the us-core-sex extension; null for any other
  sex (case 03) and with no extension (case 04),
* "SDE Payer": the Coverages with a type in "Payer Type" whose period is missing or overlaps the
  Measurement Period, with their type and period,
* "SDE Title 38 Veteran Status" and cmsTitle38VeteranStatus(): the indicator, and the recorded date
  when present.

NOTE: This library is developed in the dqm-content-cms-2026 repository:
https://github.com/cqframework/dqm-content-cms-2026/blob/main/input/cql/SupplementalDataElementsTests.cql

NOTE: This measure is currently released in MADiE:
https://madie.cms.gov/measures/6b28332e5b2a42e93507b8fc/edit/details/
*/
library SupplementalDataElementsTests version '0.1.000'

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1'

include SupplementalDataElements version '6.2.000' called SDE

parameter "Measurement Period" Interval<DateTime>default Interval[@2026-01-01T00:00:00.000, @2027-01-01T00:00:00.000 )

context Patient

/*
 * Helpers
 */

// The case is the test case label, which is the patient's given name. The patient id (and the name of
// the test case folder) is a GUID, as MADiE expects, so it doesn't say which case this is.
define "Case": FHIRHelpers.ToString(First(Patient.name.given))

// Each coding as 'system|code'. A null coding gives a null entry, which "Same" catches.
define function "Codings"(codings List<FHIR.Coding>):
  codings C return C.system.value + '|' + C.code.value

// True if the values are exactly the expected values, in any order. Length, not Count: Count skips
// null entries, so a null coding would pass.
define function "Same"(values List<String>, expected List<String>):
  Length(values) = Length(expected)
    and values includes expected

define "OMB": 'urn:oid:2.16.840.1.113883.6.238|'
define "SOPT": 'https://nahdo.org/sopt|'
define "Title 38": 'http://terminology.hl7.org/CodeSystem/us-title-38-veteran-status-codes|'

// The "SDE Payer" entry whose type has the given Source of Payment Typology code
define function "Payer"(code String):
  singleton from (
    SDE."SDE Payer" P
      where "Codings"(P.code.coding) contains ("SOPT" + code)
  )

/*
 * SDE Ethnicity
 */

define TestSDEEthnicityCodings:
  case "Case"
    when '01-Male-Single-Race' then "Same"("Codings"(SDE."SDE Ethnicity".coding), { "OMB" + '2186-5' })
    when '02-Female-Multiple-Races' then "Same"("Codings"(SDE."SDE Ethnicity".coding), { "OMB" + '2135-2', "OMB" + '2148-5' })
    // No OMB category: the codings are the detailed ethnicity only, with no null entry
    when '03-Unknown-Sex-Detailed-Only' then "Same"("Codings"(SDE."SDE Ethnicity".coding), { "OMB" + '2148-5' })
    else true
  end

define TestSDEEthnicityText:
  case "Case"
    when '01-Male-Single-Race' then SDE."SDE Ethnicity".text.value = 'Not Hispanic or Latino'
    when '02-Female-Multiple-Races' then SDE."SDE Ethnicity".text.value = 'Mexican'
    when '03-Unknown-Sex-Detailed-Only' then SDE."SDE Ethnicity".text.value = 'Mexican'
    else true
  end

define TestSDEEthnicityMissing:
  case "Case"
    when '04-No-Extensions' then SDE."SDE Ethnicity" is null
    else true
  end

/*
 * SDE Race
 */

define TestSDERaceCodings:
  case "Case"
    when '01-Male-Single-Race' then "Same"("Codings"(SDE."SDE Race".coding), { "OMB" + '2106-3' })
    when '02-Female-Multiple-Races' then "Same"("Codings"(SDE."SDE Race".coding), { "OMB" + '2106-3', "OMB" + '2054-5', "OMB" + '2108-9' })
    // Text only: no codings
    when '03-Unknown-Sex-Detailed-Only' then not exists SDE."SDE Race".coding
    else true
  end

define TestSDERaceText:
  case "Case"
    when '01-Male-Single-Race' then SDE."SDE Race".text.value = 'White'
    when '02-Female-Multiple-Races' then SDE."SDE Race".text.value = 'White and Black'
    when '03-Unknown-Sex-Detailed-Only' then SDE."SDE Race".text.value = 'Declined'
    else true
  end

define TestSDERaceMissing:
  case "Case"
    when '04-No-Extensions' then SDE."SDE Race" is null
    else true
  end

/*
 * SDE Sex
 */

define TestSDESex:
  case "Case"
    when '01-Male-Single-Race' then SDE."SDE Sex" ~ SDE."Male (finding)"
    when '02-Female-Multiple-Races' then SDE."SDE Sex" ~ SDE."Female (finding)"
    // asked-declined is neither
    when '03-Unknown-Sex-Detailed-Only' then SDE."SDE Sex" is null
    when '04-No-Extensions' then SDE."SDE Sex" is null
    else true
  end

/*
 * SDE Payer
 */

define TestSDEPayer:
  case "Case"
    when '01-Male-Single-Race' then "Same"(flatten (SDE."SDE Payer" P return "Codings"(P.code.coding)), { "SOPT" + '1' })
    // Included: no period (2) and ongoing from before the Measurement Period (40037). Excluded: ended
    // before (40036), starts after (4), and a type that isn't in "Payer Type"
    when '02-Female-Multiple-Races' then "Same"(flatten (SDE."SDE Payer" P return "Codings"(P.code.coding)), { "SOPT" + '2', "SOPT" + '40037' })
    when '03-Unknown-Sex-Detailed-Only' then not exists SDE."SDE Payer"
    when '04-No-Extensions' then not exists SDE."SDE Payer"
    else true
  end

// `same day as`, not `=`: the periods are FHIR dateTimes with day precision ("2026-01-01"), and in the
// MADiE engine (fqm-execution) they aren't `=` to a Date or DateTime literal of the same day.
define TestSDEPayerPeriod:
  case "Case"
    when '01-Male-Single-Race' then
      "Payer"('1').period.start.value same day as @2026-01-01T
        and "Payer"('1').period.end.value same day as @2026-12-31T
    when '02-Female-Multiple-Races' then
      "Payer"('2') is not null
        and "Payer"('2').period is null
        and "Payer"('40037').period.start.value same day as @2025-07-01T
        and "Payer"('40037').period.end is null
    else true
  end

/*
 * SDE Title 38 Veteran Status
 */

define TestSDETitle38VeteranStatus:
  case "Case"
    when '01-Male-Single-Race' then "Same"("Codings"(SDE."SDE Title 38 Veteran Status".coding), { "Title 38" + 'confirmed' })
    when '02-Female-Multiple-Races' then "Same"("Codings"(SDE."SDE Title 38 Veteran Status".coding), { "Title 38" + 'not-confirmed' })
    when '03-Unknown-Sex-Detailed-Only' then SDE."SDE Title 38 Veteran Status" is null
    when '04-No-Extensions' then SDE."SDE Title 38 Veteran Status" is null
    else true
  end

define TestCmsTitle38VeteranStatusRecorded:
  case "Case"
    when '01-Male-Single-Race' then Patient.cmsTitle38VeteranStatus().recorded.value = @2025-06-01T09:00:00Z
    when '02-Female-Multiple-Races' then
      Patient.cmsTitle38VeteranStatus() is not null
        and Patient.cmsTitle38VeteranStatus().recorded is null
    when '04-No-Extensions' then Patient.cmsTitle38VeteranStatus() is null
    else true
  end

define _Passed:
  TestSDEEthnicityCodings
    and TestSDEEthnicityText
    and TestSDEEthnicityMissing
    and TestSDERaceCodings
    and TestSDERaceText
    and TestSDERaceMissing
    and TestSDESex
    // Excluded: TestSDEPayer and TestSDEPayerPeriod pass in the Java engine and in fqm-execution with the
    // VSAC expansion of "Payer Type", but MADiE gives the engine an empty expansion of it (ExpandValueSet
    // returns no codes), so no Coverage is in "Payer Type" there.
    // and TestSDEPayer
    // and TestSDEPayerPeriod
    and TestSDETitle38VeteranStatus
    and TestCmsTitle38VeteranStatusRecorded
