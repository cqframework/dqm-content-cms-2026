# CQMCumulativeMedicationDurationTests test cases

Test data for the `CQMCumulativeMedicationDurationTests` CQL library, evaluated by the CQL VS Code
extension (`CQL: Execute`) or cql-mcp. Each subfolder is one patient context (**`Patient.id` must equal
the folder name**).

MADiE expects patient ids to be GUIDs, so each case is identified by its **label** (`example-1-a`, named
after the examples in the library's header comment), kept in the Patient's given name. Every resource has
a readable **key** in an identifier with the system `http://madie.cms.gov/fhir/NamingSystem/<type>-identifiers`
(`<type>` the resource type in lowercase): the label for the Patient, the resource's id otherwise. Each
case also has a test case `MeasureReport` with its description and the Cohort group (`Group_1` /
`InitialPopulation_1`, count 1).

The expected results are in the library's `TestCumulativeDuration` and `TestCumulativeMedicationDuration`.
To check a run:

```
python .claude/skills/cql/check_results.py --mcp CQMCumulativeMedicationDurationTests
```

[CQMCumulativeMedicationDurationTests.zip](CQMCumulativeMedicationDurationTests.zip) packages these cases
for import into MADiE. Rebuild it after changing the data:

```
python scripts/make_test_case_zip.py input/tests/CQMCumulativeMedicationDurationTests
```

## Data

The medications are RxNorm `1049593` oxycodone hydrochloride 60 MG 12 HR Extended Release Oral Tablet,
with US Quality Core profiles. Examples 5 and 6 originally referenced a Medication, Practitioner,
Location and MedicationRequest that weren't in the case; MADiE drops a resource whose reference doesn't
resolve, so those references were removed and the medication given as a code.

US Core requires a `requester` on a MedicationRequest whose intent is `order` (us-core-21), so each
case with a MedicationRequest has a Practitioner, `pr-<label>`, as its requester.

## Cases

| Label | Folder | Resources | Description |
| --- | --- | --- | --- |
| example-1-a | `01132ffd-3cac-4748-a40d-20de00d4872e` | `example-1-a`, `pr-example-1-a` | MedicationRequest, 2 tabs 3 times a day, quantity 180, 2 refills, with a boundsPeriod: CumulativeDuration 90 days. |
| example-1-b | `bafa0351-4d83-4d15-8149-8724b62238f5` | `example-1-b`, `pr-example-1-b` | MedicationRequest, 2 tabs 3 times a day, quantity 180, 2 refills, with an expectedSupplyDuration: CumulativeDuration 90 days. |
| example-1-c | `7cef1fbc-1a88-4d98-a536-8ea06f6b569b` | `example-1-c`, `pr-example-1-c` | MedicationRequest, 2 tabs 3 times a day, quantity 180, 2 refills, calculated from the dosing: CumulativeDuration 90 days. |
| example-2-a | `a9d8c02f-d047-4d53-a820-28ca6bbf53b8` | `example-2-a` | MedicationDispense, 2 tabs 3 times a day, quantity 180, with a daysSupply: CumulativeDuration 30 days. |
| example-2-b | `d59b6744-7793-4e24-b4d1-c6db248c0b88` | `example-2-b` | MedicationDispense, 2 tabs 3 times a day, quantity 180, calculated from the dosing: CumulativeDuration 30 days. |
| example-3-a | `f5cf6580-baad-4bc6-9b4f-77f5a1ba27b7` | `example-3-a`, `pr-example-3-a` | MedicationRequest, half a tab twice a day, quantity 30, 2 refills, with a boundsPeriod: CumulativeDuration 90 days. |
| example-3-b | `a5b9ea57-435f-482a-a1e5-641000bf0201` | `example-3-b`, `pr-example-3-b` | MedicationRequest, half a tab twice a day, quantity 30, 2 refills, with an expectedSupplyDuration: CumulativeDuration 90 days. |
| example-3-c | `20526bdb-5e64-4615-902c-770dd6494363` | `example-3-c`, `pr-example-3-c` | MedicationRequest, half a tab twice a day, quantity 30, 2 refills, calculated from the dosing: CumulativeDuration 90 days. |
| example-4-a | `706c9fce-0221-40e6-bcbf-c0991dc8be8b` | `example-4-a` | MedicationDispense, half a tab twice a day, quantity 30, with a daysSupply: CumulativeDuration 30 days. |
| example-4-b | `a1cf928b-75f0-4ce0-9a85-dbac00033ab3` | `example-4-b` | MedicationDispense, half a tab twice a day, quantity 30, calculated from the dosing: CumulativeDuration 30 days. |
| example-5 | `a8538ca1-6712-46a8-ac4d-2dec8648c876` | `example-5`, `pr-example-5` | MedicationRequest, 5 ml 3 times a day, quantity 150 ml, no refills: CumulativeDuration 10 days. |
| example-6 | `0dbc943d-cdd7-480e-9c9b-b616cf2e45d6` | `example-6` | MedicationDispense, 5 ml 3 times a day, quantity 150 ml, daysSupply 10 days: CumulativeDuration 10 days. |
| example-7-a | `c1fb9713-b9ce-4263-890f-6b6f0d33b8bb` | `example-7-a`, `pr-example-7-a` | MedicationRequest, 1 tab at 9am on Monday, Wednesday and Friday, quantity 36: 3/7 doses a day, CumulativeDuration 84 days. |
| example-7-b | `0a7856e1-61f9-4163-a5f3-e66938322ffb` | `example-7-b` | MedicationDispense, 1 tab at 9am on Monday, Wednesday and Friday, quantity 36: 3/7 doses a day, CumulativeDuration 84 days. |
| example-8-a | `6a153775-47ca-4412-8da3-d479e592c0b7` | `example-8-a`, `pr-example-8-a` | As example 7, with frequency 1 per 1 day: the days of the week still apply, CumulativeDuration 84 days. |
| example-8-b | `16b11c67-e51a-46f4-b96a-0fe538c00387` | `example-8-b`, `pr-example-8-b` | As example 7, with frequency 3 per 1 week: the frequency is not scaled again, CumulativeDuration 84 days. |
| example-9-a | `dceecd4c-95ae-4996-a080-5502f89b6518` | `example-9-a`, `pr-example-9-a` | MedicationRequest, when HS with no frequency, period or timeOfDay: 1 dose a day, CumulativeDuration 30 days. |
| example-9-b | `fb8b8188-c81d-47db-b71d-caeeeda70c05` | `example-9-b` | MedicationDispense, timeOfDay 08:00 and 20:00: 2 doses a day, CumulativeDuration 30 days. |
| example-9-c | `e69e942b-60cd-4620-849e-acbe04ec1bc0` | `example-9-c`, `pr-example-9-c` | MedicationRequest, frequency 2 with no period: the period defaults to 1 day, CumulativeDuration 30 days. |
| example-10-a | `4457918c-e296-4a5e-8b7a-56b9fa6c2d41` | `example-10-a`, `pr-example-10-a` | MedicationRequest, when CM and CV (breakfast and dinner): 2 doses a day, CumulativeDuration 30 days. |
| example-10-b | `17f3cd55-0d66-4eb8-8edf-57dd0481f8ce` | `example-10-b` | MedicationDispense, when C (with meals): 3 doses a day, CumulativeDuration 30 days. |
| example-10-c | `370f89e9-fa82-4196-a290-b645688caf27` | `example-10-c`, `pr-example-10-c` | MedicationRequest, when MORN and EVE (EventTiming): 2 doses a day, CumulativeDuration 30 days. |
| example-10-d | `de3baea1-ce6c-4f6a-9ac3-6aba6a8c1956` | `example-10-d`, `pr-example-10-d` | MedicationRequest, timing.code BID with no repeat: 2 doses a day, CumulativeDuration 30 days. |
| example-10-e | `2a3d8dc0-a530-49f4-81cb-ad0a2447bbbc` | `example-10-e`, `pr-example-10-e` | MedicationRequest, timing.code SNOMED CT 229798009 Three times daily: 3 doses a day, CumulativeDuration 30 days. |
| example-10-f | `372cfb5d-e33e-491c-b3be-c46ee98f564e` | `example-10-f` | MedicationDispense, timing.code QOD: 0.5 doses a day, CumulativeDuration 30 days. |
| example-10-g | `d7cd7c39-9293-455d-91f8-72d4677c0835` | `example-10-g`, `pr-example-10-g` | MedicationRequest, timing.code with an unrecognized local coding and QID: 4 doses a day, CumulativeDuration 30 days. |
| example-10-h | `393a3e42-6f55-48d7-9f43-d3e769f26169` | `example-10-h`, `pr-example-10-h` | MedicationRequest, timing.code BID on Monday, Wednesday and Friday: 6/7 doses a day, CumulativeDuration 42 days. |
| example-11-a | `cea6c5c8-e194-4d81-9150-166181381ee5` | `example-11-a`, `pr-example-11-a` | MedicationRequest, expectedSupplyDuration 4 wk with 2 refills: CumulativeDuration 84 days. |
| example-11-b | `99d65099-6567-401c-836e-da0358a877c7` | `example-11-b`, `pr-example-11-b` | MedicationRequest, expectedSupplyDuration 1 mo (30 days): CumulativeDuration 30 days. |
| example-11-c | `5affa719-5702-4429-b54b-12aa0df0f18e` | `example-11-c` | MedicationDispense, daysSupply 2 wk: CumulativeDuration 14 days. |
| example-11-d | `09569699-f592-48e2-bfd1-3be9e8702c23` | `example-11-d` | MedicationDispense, daysSupply 30 with the free-text unit 'days': CumulativeDuration 30 days. |
| example-11-e | `86033ef9-2fd4-44f0-ad86-47b9d1d3e93d` | `example-11-e` | MedicationDispense, daysSupply 72 h: CumulativeDuration 3 days. |
| example-11-f | `3e692702-a6ff-43db-948f-5ac17a34b79f` | `example-11-f`, `pr-example-11-f` | MedicationRequest, expectedSupplyDuration in a unit toDays doesn't handle (2 ms), so calculated from the quantity: CumulativeDuration 30 days. |
| example-12-a | `84cb916e-4607-4670-a000-a561c5848cbd` | `example-12-a`, `pr-example-12-a` | MedicationRequest, doseRange 1-2 tab BID: the high is used, CumulativeDuration 30 days. |
| example-12-b | `eb3fced7-b7ce-419c-b48c-c3572aa5e54a` | `example-12-b` | MedicationDispense, doseRange 1-2 tab BID: the high is used, CumulativeDuration 30 days. |
| example-12-c | `8e2bea81-a468-4666-96ce-b196d9e9b0fe` | `example-12-c`, `pr-example-12-c` | MedicationRequest, doseRange with no high, BID, with a boundsPeriod: the boundsPeriod is used, CumulativeDuration 30 days. |
| example-12-d | `83a3a836-fe19-4272-a16c-10a4ffbd9bc5` | `example-12-d` | MedicationDispense, doseRange with no high, BID, daysSupply 30 d: CumulativeDuration 30 days. |
| example-13-a | `bef45c6d-0449-446f-a933-351d57949d80` | `example-13-a` | MedicationAdministration, effectiveDateTime, with the illustrative 14-day therapeutic duration: CumulativeDuration 14 days. |
| example-13-b | `036fb12b-f140-4167-953c-9d658bc99aec` | `example-13-b` | MedicationAdministration, effectivePeriod, with the illustrative 14-day therapeutic duration: CumulativeDuration 14 days. |
| example-14-a | `5d28ee85-b050-4bf4-9252-761235c1045b` | `example-14-a-1`, `example-14-a-2`, `example-14-a`, `pr-example-14-a` | Two MedicationDispenses out of date order and a MedicationRequest: sorted before rolling out, CumulativeDuration and CumulativeMedicationDuration 58 days. |
| example-14-b | `09b2846f-4843-4b14-a945-74b9cbd9c045` | `example-14-b-1`, `example-14-b-2` | Two MedicationDispenses with the same date and days supply: CumulativeDuration 30 days (collapsed), CumulativeMedicationDuration 60 days (rolled out). |
