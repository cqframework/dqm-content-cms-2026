# FHIRBuildersTests test cases

Test cases for [FHIRBuildersTests](../../cql/FHIRBuildersTests.cql). The tests build their FHIR values
inline and need no patient data, but MADiE runs a measure only against a test case, so there is one
case with just a Patient. Its MeasureReport expects the patient in the Initial Population, i.e.
`_Passed` true.

| Folder | Label | Data | Tests |
| --- | --- | --- | --- |
| `8c1e927d-2569-424c-a511-d0d700f2b670` | `01-No-Data` | Patient only | Every test |

`FHIRBuildersTests.zip` is the MADiE import of this folder; rebuild it with
`python scripts/make_test_case_zip.py input/tests/FHIRBuildersTests` after any change.
