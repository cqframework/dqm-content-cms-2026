# ClaimCommonTests test cases

Test data for the `ClaimCommonTests` CQL library. The tests run ClaimCommon's functions over the claims
and explanations of benefit in these cases; only the tests of ClaimCommon's code declarations and value
set need no data.

Each subfolder is one patient context (**`Patient.id` must equal the folder name**). MADiE expects
patient ids to be GUIDs, so the patient ids (and folder names) are GUIDs, and each case is identified by
its **label**, kept in the Patient's given name (e.g. `02-Claims`). The library's `Case` define reads the
label from there. Each case also has a test case `MeasureReport` with the expected result for MADiE's
Cohort group: `Group_1` / `InitialPopulation_1` with a count of 1, since `_Passed` is true for every
case when the tests pass.

MADiE replaces resource ids that aren't GUIDs with new GUIDs on import, so the tests don't rely on
resource ids. Each claim and explanation of benefit has a readable **key** (its id, e.g.
`clm-02-cancelled`) in an identifier with the system
`http://madie.cms.gov/fhir/NamingSystem/<type>-identifiers` (`<type>` the resource type in lowercase),
and the tests find resources by that key. `TestCaseData` checks that each case has exactly the expected
resources, so a test that expects a null result can't pass because its resource is missing.

Every test expression is evaluated for every case and must be `true`: `false` or `null` is a failure.
To run and check the tests, run the suite with cql-mcp (`cql_test_run_suite`, suite root `input/tests`,
suite name `ClaimCommonTests`), then:

```
python .claude/skills/cql/check_results.py --mcp ClaimCommonTests
```

or the same without `--mcp` after Execute CQL.

[ClaimCommonTests.zip](ClaimCommonTests.zip) packages these cases for import into MADiE. Rebuild it
after changing the data:

```
python scripts/make_test_case_zip.py input/tests/ClaimCommonTests
```

## Data

Only data that conforms to the profiles is tested: a claim or explanation of benefit always has a
status and a use, for example, since both are required.

The claims carry the US Quality Core Claim profile, and the required `created`, `provider`, `priority`
and `insurance` elements; unless noted, each has the billable period, diagnosis, procedure and item of
ClaimElementsTests' `clm-03-active`, which nothing in this library reads. US Quality Core has no
ExplanationOfBenefit profile, so the explanations of benefit carry the base FHIR profile and are
retrieved as `[FHIR.ExplanationOfBenefit]`. MADiE leaves a resource out of execution when a reference
doesn't resolve within the bundle, so each case with claims or explanations of benefit has the
resources they reference: a provider Organization `org-<NN>-provider`, and a Coverage `cov-<NN>` whose
payor is the Organization `org-<NN>-payer`.

The validator doesn't know the CARIN Blue Button code systems (`C4BBInstitutionalClaimSubType`,
`C4BBSupportingInfoType`, `C4BBClaimDiagnosisType`) unless that package is loaded; ClaimCommon uses the
first two.

## Cases

| # | Case | Folder (patient id) | Data | Point being tested |
|---|------|---------------------|------|--------------------|
| 01 | No-Claims | `fd7b43e2-80dd-442a-978a-66268e00e00a` | none | The list functions return nothing, and the invariants hold trivially |
| 02 | Claims | `a50a4413-f812-4fb7-8534-f42cfe8c7b6e` | Seven claims (status, use, type, subtype): `clm-02-active-institutional` (active, claim, institutional, inpatient), `clm-02-active-professional` (active, claim, professional), `clm-02-cancelled` (cancelled, claim, institutional, outpatient), `clm-02-draft` (draft, claim, professional), `clm-02-entered-in-error` (entered-in-error, claim, pharmacy), `clm-02-preauthorization` (active, preauthorization, oral), `clm-02-predetermination` (active, predetermination, vision) | The Claim status, use, type and subtype functions, singly and over the list |
| 03 | Explanation-Of-Benefit | `88e7836c-9aab-4ed7-8e08-aac070e075c4` | Seven explanations of benefit, `eob-03-*`, with the statuses, uses, types and subtypes of the claims in case 02 | The ExplanationOfBenefit status, use, type and subtype functions, singly and over the list |
| 04 | Claim-Details | `b32cb8cd-a3ce-4a69-aed7-aa0f830f9c06` | `clm-04-type-other-system`: type NUBC type of bill `0111` only. `clm-04-type-two-codings`: type of bill `0111` and claim-type `institutional`. `clm-04-supporting-info`: admission type (NUBC priority `1`), discharge status (NUBC `01`), point of origin (NUBC `4`). `clm-04-discharge-status-only`, `clm-04-point-of-origin-only`. `clm-04-category-other-system`: discharge status `01` with the base FHIR category `claiminformationcategory#discharge`. `clm-04-no-supporting-info`. `clm-04-details`: diagnoses typed 1 principal, 2 admitting, 3 admitting and principal, 4 CARIN `C4BBClaimDiagnosisType#principal`, 5 none; procedures typed 1 primary, 2 secondary, 3 none; items serviced 1 on 2024-03-01, 2 2024-03-01T08:00Z to 03-05T10:00Z, 3 from 2024-03-01T08:00Z with no end, 4 not at all | A type is matched by system and code, and by any of its codings; `dischargeStatus()` and `pointOfOrigin()`, missing, with another category, and with no supporting info; the diagnosis and procedure type functions; `toServicedInterval()` for a date, a period, an open period and nothing |
