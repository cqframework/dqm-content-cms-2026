# CQMConceptsTests test cases

Patient data for [CQMConceptsTests](../../cql/CQMConceptsTests.cql). Most of CQMConceptsTests builds its
fixtures inline and needs no data. These cases are for the tests of the `TESTING SUPPORT:` retrieves in
CQMConcepts, which retrieve encounters by each CQMConcepts encounter value set, for the Condition and
AllergyIntolerance tests, and for the `toActivityExtent()` tests. Those can't use fixtures built in CQL:
`prevalencePeriod()`, `relevantDate()` and `relevantPeriod()` test the type of the onset and abatement
with `is`, and MADiE's engine (cql-execution) throws "Patient Source does not support Is operation" for a
value built with an instance selector
([cql-execution#391](https://github.com/cqframework/cql-execution/issues/391)). For the same reason
`toActivityExtent()` is tested on retrieved data: `codeOptions()` and `notDoneValueSet()` cast the
extension value with `as`, which works on retrieved data but not on a fixture built in CQL. Run the library with the
CQL extension's **Execute CQL** command; results are written to
[../results/CQMConceptsTests.txt](../results/CQMConceptsTests.txt).

MADiE expects patient ids to be GUIDs, so the patient ids (and folder names) are GUIDs, and each case
is identified by its **label**, kept in the Patient's given name (e.g. `01-Value-Set-Encounters`).
The library's `Case` define reads the label from there. Each case also has a test case `MeasureReport`
(`isTestCase`), whose `cqfm-testCaseDescription` extension holds the case's description, and whose
group (`Group_1` / `InitialPopulation_1`, count 1) is the expected result in MADiE.

MADiE also replaces resource ids that aren't GUIDs with new GUIDs on import, so the tests don't rely on
resource ids. Every resource has a readable **key** in an identifier with the system
`http://madie.cms.gov/fhir/NamingSystem/<type>-identifiers` (`<type>` the resource type in lowercase,
e.g. `medicationrequest`): the label for the Patient, and the resource's id (e.g. `ed-01`) otherwise.
The tests find resources by that key.

To add a case, run `python .claude/skills/cql/new_test_case.py CQMConceptsTests <label> "<description>"`
from the repo root, add its resources with `subject` references to `Patient/<guid>` and a key identifier
each, and rebuild the zip with `python scripts/make_test_case_zip.py input/tests/CQMConceptsTests`.

## Cases

| # | Case | Folder (patient id) | Data | Point being tested |
|---|---|---|---|---|
| 01 | `01-Value-Set-Encounters` | `8a611c20-2ff6-4c60-9a61-98420dafe057` | Finished encounters `ed-01` (SNOMED `4525004`), `inp-01` (`32485007`), `icu-01` (HSLOC `1027-2`), `obs-01` (`448951000124107`), `surg-01` (`110468005`), and `checkup-01` (`185349003`, Encounter for check up) | Each `TESTING SUPPORT:` retrieve returns exactly the encounter typed with its value set's member code; `checkup-01` is in none of the value sets and returned by none of the retrieves |
| 02 | `02-No-Encounters` | `fc1cccc7-2133-4ab6-a58a-0df6ce5d4fd6` | A patient only | Every retrieve is empty |
| 03 | `03-Condition-Allergy-Periods` | `8429c49b-1f43-437e-a8a2-256905d62f8a` | US Quality Core Problems and Health Concerns Conditions `cond-*` and AllergyIntolerances `ai-*`, one per combination of clinical status, onset (dateTime, Period, or an age Range: `cond-resolved-onset-range` with low and high, `cond-resolved-onset-range-high` and `ai-resolved-onset-range-high` with only a high value), abatement (dateTime or Period; for AllergyIntolerance the `allergyintolerance-abatement` extension), asserted date (`condition-assertedDate` extension) and recorded date; the key says what each has, e.g. `cond-resolved-periods`, `ai-active-recorded` | `prevalencePeriod()`, `relevantDate()` and `relevantPeriod()`; each test finds its resource by key |
| 04 | `04-Activity-Extent` | `a063b1d4-a158-4df5-97e8-057a8d2e98d0` | US Quality Core ServiceRequests whose code has a `codeOptions` extension referencing the Outpatient Surgery Service value set, unversioned (`sr-code-options`) and versioned `\|20250501` (`sr-code-options-version`), and one with only a SNOMED coding, `110468005` (`sr-code`); US Quality Core ServiceNotRequested resources whose code has a `notDoneValueSet` extension referencing the Outpatient Surgery Service value set (`snr-not-done-value-set`), or that and a `codeOptions` extension referencing the Observation Services value set (`snr-code-options-and-not-done-value-set`) | `toActivityExtent()` returns the value set referenced by a `codeOptions` extension (with its version, if any), else by a `notDoneValueSet` extension, else the CodeableConcept |

The member codes are the ones the inline value set tests use (`TestEmergencyDepartmentVisitValueSet`,
...), confirmed against the expansions in `input/vocabulary/valueset/external/`.

Case 03 has only resources that conform to the profiles, since a retrieve is expected to return
conforming data. So there is no active Condition with an abatement (`con-4` allows one only with an
inactive, resolved or remission status), and no clinical status from another code system (a required
binding). Its dates are the ones the library defines (`"Onset Date"`, `"Abatement Date"`, ...): onset
2024-01-10 (an onset Period ends 2024-01-20), asserted 2024-01-12, recorded 2024-01-15, abatement
2024-06-01 (an abatement Period starts 2024-05-01), all at 12:00Z. The AllergyIntolerance code is RxNorm
`7980` (penicillin G), from the profile's extensible substance value set.

`TestProfiledConditionPeriods` and `TestProfiledAllergyIntolerancePeriods` are false for case 03 in VS
Code and are left out of `_Passed`. The Java engine evaluates `Interval[null, null]` to null rather than
the maximum interval, which is what `Period()` builds for an active resource with no start date
([clinical_quality_language#1850](https://github.com/cqframework/clinical_quality_language/issues/1850),
fix in progress in [#1960](https://github.com/cqframework/clinical_quality_language/pull/1960)). They
pass in MADiE. Restore them in `_Passed` once the fix is released.
