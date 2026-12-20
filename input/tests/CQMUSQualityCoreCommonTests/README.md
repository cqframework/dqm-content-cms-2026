# CQMUSQualityCoreCommonTests test cases

Patient data for [CQMUSQualityCoreCommonTests](../../cql/CQMUSQualityCoreCommonTests.cql). Every
CQMUSQualityCoreCommon function reads an extension value with `as`, or calls `toActivityExtent()`, which
does. That works on retrieved data, but MADiE's engine (cql-execution) throws "Patient Source does not
support Is operation" for a value built in CQL
([cql-execution#391](https://github.com/cqframework/cql-execution/issues/391)), so the tests read their
resources from patient data. Run the library with the CQL extension's **Execute CQL** command; results are
written to [../results/CQMUSQualityCoreCommonTests.txt](../results/CQMUSQualityCoreCommonTests.txt).

MADiE expects patient ids to be GUIDs, so the patient id (and folder name) is a GUID, and each case is
identified by its **label**, kept in the Patient's given name. The library's `Case` define reads the
label from there. Each case also has a test case `MeasureReport` (`isTestCase`), whose
`cqfm-testCaseDescription` extension holds the case's description, and whose group (`Group_1` /
`InitialPopulation_1`, count 1) is the expected result in MADiE.

MADiE also replaces resource ids that aren't GUIDs with new GUIDs on import, so the tests don't rely on
resource ids. Every resource has a readable **key** in an identifier with the system
`http://madie.cms.gov/fhir/NamingSystem/<type>-identifiers` (`<type>` the resource type in lowercase):
the resource's id (e.g. `proc-nd-value-set`). The tests find resources by that key.

To add a case, run `python .claude/skills/cql/new_test_case.py CQMUSQualityCoreCommonTests <label> "<description>"`
from the repo root, add its resources with `subject` references to `Patient/<guid>` and a key identifier
each, and rebuild the zip with `python scripts/make_test_case_zip.py input/tests/CQMUSQualityCoreCommonTests`.

## Cases

| # | Case | Folder (patient id) | Data | Point being tested |
|---|---|---|---|---|
| 01 | `01-Accessors` | `e64c167f-36eb-4363-9d81-95edae84d912` | For each US Quality Core negation profile (CommunicationNotDone `comm-nd-*`, DeviceNotRequested `dev-nr-*`, ImmunizationNotDone `imm-nd-*`, MedicationAdministrationNotDone `mad-nd-*`, MedicationDispenseDeclined `mdd-*`, MedicationNotRequested `mnr-*`, ObservationCancelled `obs-canc-*`, ProcedureNotDone `proc-nd-*`, ServiceNotRequested `snr-*`, TaskRejected `task-rej-*`), a `-value-set` resource whose code is only a `notDoneValueSet` extension (the Patient Declined value set) and a `-code` resource whose code has a coding; each has the profile's required extensions (`recorded` 2026-03-01T10:00Z, `doNotPerformReason`, the DeviceRequest `doNotPerform` modifier extension, `notDoneReason`) with the reason SNOMED `183944003`. Procedures `proc-recorded` and `proc-not-recorded`; Encounter `enc-01` with a rank 1 diagnosis that has `presentOnAdmission` `Y` and a rank 2 diagnosis without it (Conditions `cond-poa`, `cond-no-poa`); FamilyMemberHistory `fmh-01` with conditions whose abatement is a date (with severity `24484000`), a boolean, an Age (45 a), and none; ServiceRequest `sr-focus`, the TaskRejected focus; Practitioner `pr-01-accessors`, the MedicationNotRequested requester (US Core requires one when intent is `order`) | Each `...Extent()` function returns the value set for a `notDoneValueSet` code and the CodeableConcept otherwise; `recorded()`, `doNotPerformReason()`, `doNotPerform()`, `notDoneReason()`, `reasonRefused()`, `presentOnAdmission()`, and the condition-level `abatement()` and `severity()` read their extensions, and return null when an optional extension is absent |

The data conforms to the US Quality Core 0.5.0 profiles, since a retrieve is expected to return
conforming data, so extensions a profile requires are never absent.

## Java engine

In VS Code (translator and engine 5.5.0), `presentOnAdmission()`, `abatement()` and `severity()` fail at
run time with "Could not resolve call to operator ... (FHIR.DiagnosisComponent)" when the calls are
compiled with `signatureLevel` `Overloads`. Their parameter is a backbone element
(`Encounter.Diagnosis`, `FamilyMemberHistory.Condition`), and without a signature in the ELM the engine
matches the function by the run-time type, which it names after the HAPI class. This repo's
`input/cql/cql-options.json` therefore sets `signatureLevel` to `All`, and with it every test passes.
MADiE's engine doesn't resolve functions by type, so it isn't affected either way.
