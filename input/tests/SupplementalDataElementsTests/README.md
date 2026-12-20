# SupplementalDataElementsTests test cases

Test data for the `SupplementalDataElementsTests` CQL library, evaluated by the CQL VS Code extension
(`CQL: Execute`). Each subfolder is one patient context (**`Patient.id` must equal the folder
name**); results are written to
[../results/SupplementalDataElementsTests.txt](../results/SupplementalDataElementsTests.txt).

MADiE expects patient ids to be GUIDs, so each case is identified by its **label**, kept in the
Patient's given name. Every resource, the Patient included, has a readable **key** in an identifier
with the system `http://madie.cms.gov/fhir/NamingSystem/<type>-identifiers` (`<type>` the resource type
in lowercase) (the label for the Patient, the resource's id otherwise). Each case also has a test case
`MeasureReport` with its description and the Cohort group (`Group_1` / `InitialPopulation_1`, count 1).

To check a run:

```
python .claude/skills/cql/check_results.py SupplementalDataElementsTests
```

[SupplementalDataElementsTests.zip](SupplementalDataElementsTests.zip) packages these cases for import
into MADiE. Rebuild it after changing the data:

```
python scripts/make_test_case_zip.py input/tests/SupplementalDataElementsTests
```

## Coding

- Race and ethnicity: CDC Race and Ethnicity (`urn:oid:2.16.840.1.113883.6.238`): `2106-3` White,
  `2054-5` Black or African American, `2108-9` European (detailed), `2135-2` Hispanic or Latino,
  `2186-5` Not Hispanic or Latino, `2148-5` Mexican (detailed).
- Sex (`us-core-sex`): SNOMED CT `248153007` Male, `248152002` Female; Data Absent Reason `asked-declined`
  (SNOMED CT `184115007` Patient sex unknown is no longer in the bound VSAC value set "Sex", 2.16.840.1.113762.1.4.1240.3).
- Title 38 veteran status indicator: US Title 38 Veteran Status Codes
  (`http://terminology.hl7.org/CodeSystem/us-title-38-veteran-status-codes`): `confirmed`, `not-confirmed`.
- Coverage type: Source of Payment Typology (`https://nahdo.org/sopt`), members of "Payer Type"
  (SOPT 10.0, as VSAC expands it since 2026-12-14): `1` Medicare, `2` Medicaid, `4` Department of
  Correction Health Program, `40036` State or Local Government Health Insurance Plan or Program, `40037`
  Commercial Health Insurance Plan. SOPT 10.0 dropped codes `3` and `5`, which these cases used before. `cov-02-other-type` uses v3-ActCode `PUBLICPOL`, which isn't in "Payer Type".

Each Coverage's payor is an Organization in the same case, so every reference resolves in MADiE.

## Cases

| # | Case | Folder (patient id) | Data | Point being tested |
|---|------|---------------------|------|--------------------|
| 01 | Male-Single-Race | `adbb41e4-43ae-4979-917a-416cdf185a11` | Sex 248153007; race 2106-3; ethnicity 2186-5; Title 38 `confirmed`, recorded 2025-06-01T09:00Z; `cov-01-medicare` (1, 2026-01-01 to 2026-12-31), `org-01-payer` | Male (finding); one OMB race and ethnicity category; veteran indicator and recorded date; a payer within the Measurement Period |
| 02 | Female-Multiple-Races | `57e2fc3b-b7d6-4ccd-abf7-7fb1e61325dc` | Sex 248152002; race 2106-3, 2054-5, detailed 2108-9; ethnicity 2135-2, detailed 2148-5; Title 38 `not-confirmed`, no recorded date; `cov-02-no-period` (2), `cov-02-ongoing` (40037, from 2025-07-01), `cov-02-before` (40036, 2024-2025), `cov-02-after` (4, from 2027-01-01), `cov-02-other-type` (PUBLICPOL, 2026), `org-02-payer` | Female (finding); OMB and detailed codings together; indicator without a recorded date; payers with no period or ongoing are included, those outside the Measurement Period or not in "Payer Type" are not |
| 03 | Unknown-Sex-Detailed-Only | `ff12a106-eec5-44e7-b9c7-f9793a7bc3c4` | Sex asked-declined; race text only; ethnicity detailed 2148-5 and text, no OMB category; no Title 38; no Coverage | Sex other than male or female is null; race with no codings; ethnicity codings with no null entry for the missing OMB category |
| 04 | No-Extensions | `c21cf272-5e28-4fbe-8978-f2748c0e889a` | None | Every SDE null or empty |
