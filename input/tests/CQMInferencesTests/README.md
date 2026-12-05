# CQMInferencesTests test cases

Test data for the [CQMInferencesTests](../../cql/CQMInferencesTests.cql) CQL library, which tests the
four "... Encounter During Measurement Period" definitions of
[CQMInferences](../../cql/CQMInferences.cql). Run the library with the CQL extension's **Execute CQL**
command (results are written to [../results/CQMInferencesTests.txt](../results/CQMInferencesTests.txt)),
or with cql-mcp's `cql_test_run_suite`.

MADiE expects patient ids to be GUIDs, so the patient ids (and folder names) are GUIDs, and each case
is identified by its **label**, kept in the Patient's given name (e.g. `01-Inpatient-Timing`). The
library's `Case` define reads the label from there. Each case also has a test case `MeasureReport`
whose `cqfm-testCaseDescription` extension holds the case's description, and whose group (`Group_1` /
`InitialPopulation_1`, count 1) is the expected result in MADiE, since `_Passed` is true for every
case when the tests pass.

MADiE also replaces resource ids that aren't GUIDs with new GUIDs on import, so the tests don't rely on
resource ids. Every resource has a readable **key** in an identifier with the system
`http://madie.cms.gov/fhir/NamingSystem/<type>-identifiers` (`<type>` the resource type in lowercase):
the label for the Patient, and the resource's id (e.g. `inp-01-during`) otherwise. The tests check
which encounters a definition returns by that key.

The definitions use the 2026 Measurement Period (the CQMInferences default, and the measure's setting
in MADiE). Every encounter ends at 12:00Z, so its date is the same in any time zone the engine
normalizes to when it compares at day precision.

To check a run, including that every case name used in the tests is one of the case labels:

```
python .claude/skills/cql/check_results.py CQMInferencesTests
```

[CQMInferencesTests.zip](CQMInferencesTests.zip) packages these cases for import into MADiE. Rebuild it
after changing the data:

```
python scripts/make_test_case_zip.py input/tests/CQMInferencesTests
```

## Cases

All encounters are US Quality Core Encounters with a type code that is a member of the CQMConcepts value
set for the definition: SNOMED `32485007` (Encounter Inpatient), `4525004` (Emergency Department
Visit), `448951000124107` (Observation Services) and `110468005` (Outpatient Surgery Service).
`checkup-01` is SNOMED `185349003` (Encounter for check up), which is in none of them.

| # | Case | Folder (patient id) | Data | Point being tested |
|---|---|---|---|---|
| 01 | `01-Inpatient-Timing` | `0c39e8da-4f42-4752-9911-e4db823a11f1` | Finished inpatient encounters ending 2026-03-05 (`inp-01-during`), 2026-01-01 (`inp-01-first-day`), 2026-12-31 (`inp-01-last-day`), 2026-02-10 having started 2025-11-20 (`inp-01-starts-before`), 2025-12-31 (`inp-01-ends-before`) and 2027-01-01 (`inp-01-ends-after`); a cancelled inpatient encounter during 2026 (`inp-01-cancelled`); a finished one with no end (`inp-01-no-end`); a finished check-up visit during 2026 (`checkup-01`) | Only encounters whose period ends during the Measurement Period are returned, wherever they start, including on its first and last days; not-finished, no-end and other-type encounters aren't; the other three definitions are empty |
| 02 | `02-Encounter-Types` | `fff3c6b2-67b2-463a-9480-20fdad0eff0d` | `inp-02-during`, `ed-02-during`, `obs-02-during`, `surg-02-during` ending during 2026; `ed-02-before`, `obs-02-before`, `surg-02-before` ending in 2025 | Each definition returns exactly its own type's encounter that ends during the Measurement Period |
| 03 | `03-No-Encounters` | `f6721a6d-0180-4ea3-b903-c26653775396` | A patient only | Every definition is empty |
