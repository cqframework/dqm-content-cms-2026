/*
@description: Tests for the ClaimCommon library
@comment: Each test expression is named `Test...` and evaluates to `true` when the test passes.

The test data is in `input/tests/ClaimCommonTests/<patient id>/`, one folder per patient. Patient ids
are GUIDs, as MADiE expects, so each case is identified by its label, the patient's given name (e.g.
`02-Claims`). See the README there for what each case contains. Every expression is evaluated once per
case, so the case tests list the expected result for each case they cover, and are `true` for any other
case. Every test must be `true` on every case: `false` or `null` is a failure.

MADiE replaces resource ids that aren't GUIDs with new GUIDs on import, so the tests don't use resource
ids. Each resource has a readable key (e.g. `clm-02-cancelled`) in an identifier with the system
`http://madie.cms.gov/fhir/NamingSystem/<type>-identifiers` (`<type>` the resource type in lowercase),
and the tests find resources by that key.

The claims are retrieved with the US Quality Core Claim profile. US Quality Core has no
ExplanationOfBenefit profile, so explanations of benefit are retrieved as `[FHIR.ExplanationOfBenefit]`.
Data that doesn't conform to the profiles isn't tested: a claim or explanation of benefit without a
status or use, for example, since both are required.

Expected codes are built from code systems and codes declared in this library rather than from the
ClaimCommon code declarations, so that a wrong system or code in ClaimCommon makes a test fail instead
of being reproduced in the test. The code declarations are tested separately against independently
declared codes, and need no data, as do the value set tests, which need the expansion of the "Present
on Admission or Clinically Undetermined" value set.

`dischargeStatus()` and `pointOfOrigin()` use `single()`, which throws when more than one matching
supporting info entry is present. That behavior cannot be expressed as a passing Boolean test, so it is
not covered here.

NOTE: This library is developed in the dqm-content-cms-2026 repository:
https://github.com/cqframework/dqm-content-cms-2026/blob/main/input/cql/ClaimCommonTests.cql

NOTE: This is in the process of being established as the measure ClaimCommonTests in MADiE:
https://madie.cms.gov/measures/6b222adc5b2a42e93507a703/edit/details/
*/
library ClaimCommonTests version '0.2.000-draft'

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1'

include ClaimCommon version '0.6.000-draft'

// NOTE: MADiE checks each codesystem declaration against its list of supported code systems, by URL and by
// name: the identifier must be MADiE's name for the code system (e.g. "ClaimTypeCodes", not "ClaimType"),
// or MADiE reports "MADiE does not support the code system". The NUBC code systems aren't in MADiE's list,
// so their declarations are commented out, and the functions of the same name below build their codes
// with Code selectors, which MADiE doesn't check.
codesystem "FinancialResourceStatusCodes": 'http://hl7.org/fhir/fm-status'
codesystem "ExplanationOfBenefitStatus": 'http://hl7.org/fhir/explanationofbenefit-status'
codesystem "Use": 'http://hl7.org/fhir/claim-use'
codesystem "ClaimTypeCodes": 'http://terminology.hl7.org/CodeSystem/claim-type'
codesystem "DiagnosisRole": 'http://terminology.hl7.org/CodeSystem/diagnosis-role'
codesystem "ExampleDiagnosisTypeCodes": 'http://terminology.hl7.org/CodeSystem/ex-diagnosistype'
codesystem "ExampleProcedureTypeCodes": 'http://terminology.hl7.org/CodeSystem/ex-procedure-type'
codesystem "PresentOnAdmission": 'https://www.cms.gov/Medicare/Medicare-Fee-for-Service-Payment/HospitalAcqCond/Coding'
codesystem "C4BBInstitutionalClaimSubType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBInstitutionalClaimSubType'
codesystem "C4BBSupportingInfoType": 'http://hl7.org/fhir/us/carin-bb/CodeSystem/C4BBSupportingInfoType'
//codesystem "NUBCPatientDischargeStatus": 'https://www.nubc.org/CodeSystem/PatDischargeStatus'
//codesystem "NUBCPointOfOrigin": 'https://www.nubc.org/CodeSystem/PointOfOrigin'

context Patient

/*
 * Codes from code systems MADiE doesn't support (see the note on the codesystem declarations)
 */

define function "NUBCPatientDischargeStatus"(code String):
  Code { code: code, system: 'https://www.nubc.org/CodeSystem/PatDischargeStatus' }

define function "NUBCPointOfOrigin"(code String):
  Code { code: code, system: 'https://www.nubc.org/CodeSystem/PointOfOrigin' }

/*
 * Helpers
 */

// The case is the test case label, which is the patient's given name. The patient id (and the name of
// the test case folder) is a GUID, as MADiE expects, so it doesn't say which case this is.
define "Case": FHIRHelpers.ToString(First(Patient.name.given))

// Resources are identified by a readable key (e.g. `clm-02-cancelled`) in an identifier, not by their
// ids: MADiE replaces resource ids that aren't GUIDs with new GUIDs on import. The key's system is
// http://madie.cms.gov/fhir/NamingSystem/<type>-identifiers, <type> the resource type in lowercase.
define function "Key System"(resourceType String):
  'http://madie.cms.gov/fhir/NamingSystem/' + Lower(resourceType) + '-identifiers'

define function "ClaimKey"(claim FHIR.Claim):
  singleton from (
    claim.identifier I
      where I.system = "Key System"('Claim')
      return I.value.value
  )

define function "ExplanationOfBenefitKey"(explanationOfBenefit FHIR.ExplanationOfBenefit):
  singleton from (
    explanationOfBenefit.identifier I
      where I.system = "Key System"('ExplanationOfBenefit')
      return I.value.value
  )

// True if the claims have exactly the given keys, in any order
define function "HasClaimKeys"(claims List<FHIR.Claim>, keys List<String>):
  Count(claims) = Count(keys)
    and (claims C return all "ClaimKey"(C)) includes keys

// True if the explanations of benefit have exactly the given keys, in any order
define function "HasExplanationOfBenefitKeys"(explanationsOfBenefit List<FHIR.ExplanationOfBenefit>, keys List<String>):
  Count(explanationsOfBenefit) = Count(keys)
    and (explanationsOfBenefit E return all "ExplanationOfBenefitKey"(E)) includes keys

define "Claims": [USQualityCore.Claim]

define "Explanations Of Benefit": [FHIR.ExplanationOfBenefit]

define function "Find Claim"(key String):
  singleton from ("Claims" C where "ClaimKey"(C) = key)

define function "Find ExplanationOfBenefit"(key String):
  singleton from ("Explanations Of Benefit" E where "ExplanationOfBenefitKey"(E) = key)

define function "Diagnosis Type"(claimKey String, sequence Integer):
  (singleton from (("Find Claim"(claimKey).diagnosis) D where D.sequence = sequence)).type

define function "Procedure Type"(claimKey String, sequence Integer):
  (singleton from (("Find Claim"(claimKey).procedure) P where P.sequence = sequence)).type

define function "Item Serviced"(claimKey String, sequence Integer):
  (singleton from (("Find Claim"(claimKey).item) I where I.sequence = sequence)).serviced

/*
 * Code declarations
 */

define TestClaimStatusDeclarations:
  ClaimCommon."claim-active" ~ Code 'active' from "FinancialResourceStatusCodes"
    and ClaimCommon."claim-cancelled" ~ Code 'cancelled' from "FinancialResourceStatusCodes"
    and ClaimCommon."claim-draft" ~ Code 'draft' from "FinancialResourceStatusCodes"
    and ClaimCommon."claim-entered-in-error" ~ Code 'entered-in-error' from "FinancialResourceStatusCodes"

define TestExplanationOfBenefitStatusDeclarations:
  ClaimCommon."eob-active" ~ Code 'active' from "ExplanationOfBenefitStatus"
    and ClaimCommon."eob-cancelled" ~ Code 'cancelled' from "ExplanationOfBenefitStatus"
    and ClaimCommon."eob-draft" ~ Code 'draft' from "ExplanationOfBenefitStatus"
    and ClaimCommon."eob-entered-in-error" ~ Code 'entered-in-error' from "ExplanationOfBenefitStatus"

define TestUseDeclarations:
  ClaimCommon."use-claim" ~ Code 'claim' from "Use"
    and ClaimCommon."use-preauthorization" ~ Code 'preauthorization' from "Use"
    and ClaimCommon."use-predetermination" ~ Code 'predetermination' from "Use"

define TestTypeDeclarations:
  ClaimCommon."type-institutional" ~ Code 'institutional' from "ClaimTypeCodes"
    and ClaimCommon."type-oral" ~ Code 'oral' from "ClaimTypeCodes"
    and ClaimCommon."type-pharmacy" ~ Code 'pharmacy' from "ClaimTypeCodes"
    and ClaimCommon."type-professional" ~ Code 'professional' from "ClaimTypeCodes"
    and ClaimCommon."type-vision" ~ Code 'vision' from "ClaimTypeCodes"

define TestSubTypeDeclarations:
  ClaimCommon."subtype-inpatient" ~ Code 'inpatient' from "C4BBInstitutionalClaimSubType"
    and ClaimCommon."subtype-outpatient" ~ Code 'outpatient' from "C4BBInstitutionalClaimSubType"

define TestSupportingInfoTypeDeclarations:
  ClaimCommon."discharge-status" ~ Code 'discharge-status' from "C4BBSupportingInfoType"
    and ClaimCommon."pointoforigin" ~ Code 'pointoforigin' from "C4BBSupportingInfoType"

define TestDiagnosisRoleDeclarations:
  ClaimCommon."Billing" ~ Code 'billing' from "DiagnosisRole"

// The diagnosis type codes are declared twice, once with a diagnosistype- prefix and once by name
define TestDiagnosisTypeDeclarations:
  ClaimCommon."diagnosistype-principal" ~ Code 'principal' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."diagnosistype-admitting" ~ Code 'admitting' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."diagnosistype-discharge" ~ Code 'discharge' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Principal Diagnosis" ~ Code 'principal' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Admitting Diagnosis" ~ Code 'admitting' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Discharge Diagnosis" ~ Code 'discharge' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Clinical Diagnosis" ~ Code 'clinical' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Differential Diagnosis" ~ Code 'differential' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Laboratory Diagnosis" ~ Code 'laboratory' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Nursing Diagnosis" ~ Code 'nursing' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Prenatal Diagnosis" ~ Code 'prenatal' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Radiology Diagnosis" ~ Code 'radiology' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Remote Diagnosis" ~ Code 'remote' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Retrospective Diagnosis" ~ Code 'retrospective' from "ExampleDiagnosisTypeCodes"
    and ClaimCommon."Self Diagnosis" ~ Code 'self' from "ExampleDiagnosisTypeCodes"

define TestProcedureTypeDeclarations:
  ClaimCommon."proceduretype-primary" ~ Code 'primary' from "ExampleProcedureTypeCodes"
    and ClaimCommon."proceduretype-secondary" ~ Code 'secondary' from "ExampleProcedureTypeCodes"
    and ClaimCommon."Primary procedure" ~ Code 'primary' from "ExampleProcedureTypeCodes"

define TestPresentOnAdmissionDeclarations:
  ClaimCommon."POA-Y" ~ Code 'Y' from "PresentOnAdmission"
    and ClaimCommon."POA-N" ~ Code 'N' from "PresentOnAdmission"
    and ClaimCommon."POA-W" ~ Code 'W' from "PresentOnAdmission"
    and ClaimCommon."POA-1" ~ Code '1' from "PresentOnAdmission"
    and ClaimCommon."POA-U" ~ Code 'U' from "PresentOnAdmission"

/*
 * Value sets
 */

define TestPresentOnAdmissionOrClinicallyUndetermined:
  Code 'Y' from "PresentOnAdmission" in ClaimCommon."Present on Admission or Clinically Undetermined"
    and Code 'W' from "PresentOnAdmission" in ClaimCommon."Present on Admission or Clinically Undetermined"
    and not (Code 'N' from "PresentOnAdmission" in ClaimCommon."Present on Admission or Clinically Undetermined")
    and not (Code 'U' from "PresentOnAdmission" in ClaimCommon."Present on Admission or Clinically Undetermined")

// POA-Y is a member of the value set (see the test above), so the expression is true
define TestSupportPresentOnAdmissionOrClinicallyUndetermined:
  ClaimCommon."TESTING SUPPORT: Present on Admission or Clinically Undetermined"

/*
 * Test data
 * Each case has exactly the claims and explanations of benefit the tests expect, so that a test of a
 * resource found by its key (in particular one that expects a null result) isn't passing because the
 * resource is missing.
 */

define TestCaseData:
  case "Case"
    when '01-No-Claims' then
      not exists "Claims"
        and not exists "Explanations Of Benefit"
    when '02-Claims' then
      "HasClaimKeys"("Claims", {
        'clm-02-active-institutional', 'clm-02-active-professional', 'clm-02-cancelled', 'clm-02-draft',
        'clm-02-entered-in-error', 'clm-02-preauthorization', 'clm-02-predetermination'
      })
        and not exists "Explanations Of Benefit"
    when '03-Explanation-Of-Benefit' then
      not exists "Claims"
        and "HasExplanationOfBenefitKeys"("Explanations Of Benefit", {
          'eob-03-active-institutional', 'eob-03-active-professional', 'eob-03-cancelled', 'eob-03-draft',
          'eob-03-entered-in-error', 'eob-03-preauthorization', 'eob-03-predetermination'
        })
    when '04-Claim-Details' then
      "HasClaimKeys"("Claims", {
        'clm-04-type-other-system', 'clm-04-type-two-codings', 'clm-04-supporting-info',
        'clm-04-discharge-status-only', 'clm-04-point-of-origin-only', 'clm-04-category-other-system',
        'clm-04-no-supporting-info', 'clm-04-details'
      })
        and not exists "Explanations Of Benefit"
    else false
  end

/*
 * Claim status
 * Case 02 has seven claims: active institutional (inpatient) and professional claims, cancelled
 * (institutional, outpatient), draft (professional) and entered-in-error (pharmacy) claims, and an
 * active oral preauthorization and vision predetermination.
 */

define TestClaimIsActive:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-active-institutional').isActive()
        and not "Find Claim"('clm-02-cancelled').isActive()
        and not "Find Claim"('clm-02-draft').isActive()
        and not "Find Claim"('clm-02-entered-in-error').isActive()
    else true
  end

define TestClaimActive:
  case "Case"
    when '01-No-Claims' then not exists "Claims".active()
    when '02-Claims' then
      "HasClaimKeys"(
        "Claims".active(),
        { 'clm-02-active-institutional', 'clm-02-active-professional', 'clm-02-preauthorization', 'clm-02-predetermination' }
      )
    else true
  end

define TestClaimActiveEmpty:
  not exists (List<FHIR.Claim>{}).active()

define TestClaimIsCancelled:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-cancelled').isCancelled()
        and not "Find Claim"('clm-02-active-institutional').isCancelled()
    else true
  end

define TestClaimIsDraft:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-draft').isDraft()
        and not "Find Claim"('clm-02-active-institutional').isDraft()
    else true
  end

define TestClaimIsEnteredInError:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-entered-in-error').isEnteredInError()
        and not "Find Claim"('clm-02-active-institutional').isEnteredInError()
    else true
  end

/*
 * Claim use
 */

define TestClaimIsClaim:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-active-institutional').isClaim()
        and not "Find Claim"('clm-02-preauthorization').isClaim()
        and not "Find Claim"('clm-02-predetermination').isClaim()
    else true
  end

define TestClaimClaims:
  case "Case"
    when '01-No-Claims' then not exists "Claims".claims()
    when '02-Claims' then
      "HasClaimKeys"(
        "Claims".claims(),
        { 'clm-02-active-institutional', 'clm-02-active-professional', 'clm-02-cancelled', 'clm-02-draft', 'clm-02-entered-in-error' }
      )
    else true
  end

define TestClaimIsPreauthorization:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-preauthorization').isPreauthorization()
        and not "Find Claim"('clm-02-active-institutional').isPreauthorization()
        and not "Find Claim"('clm-02-predetermination').isPreauthorization()
    else true
  end

define TestClaimIsPredetermination:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-predetermination').isPredetermination()
        and not "Find Claim"('clm-02-active-institutional').isPredetermination()
        and not "Find Claim"('clm-02-preauthorization').isPredetermination()
    else true
  end

/*
 * Claim type
 * Case 04 has claims with a type coding from another code system, alone and alongside a claim-type coding.
 */

define TestClaimIsInstitutional:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-active-institutional').isInstitutional()
        and not "Find Claim"('clm-02-active-professional').isInstitutional()
    else true
  end

define TestClaimIsInstitutionalOtherSystem:
  case "Case"
    when '04-Claim-Details' then not "Find Claim"('clm-04-type-other-system').isInstitutional()
    else true
  end

// A type is matched by any of its codings
define TestClaimIsInstitutionalMatchesAnyCoding:
  case "Case"
    when '04-Claim-Details' then "Find Claim"('clm-04-type-two-codings').isInstitutional()
    else true
  end

define TestClaimInstitutional:
  case "Case"
    when '01-No-Claims' then not exists "Claims".institutional()
    when '02-Claims' then
      "HasClaimKeys"("Claims".institutional(), { 'clm-02-active-institutional', 'clm-02-cancelled' })
    else true
  end

define TestClaimIsProfessional:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-active-professional').isProfessional()
        and not "Find Claim"('clm-02-active-institutional').isProfessional()
    else true
  end

define TestClaimProfessional:
  case "Case"
    when '01-No-Claims' then not exists "Claims".professional()
    when '02-Claims' then
      "HasClaimKeys"("Claims".professional(), { 'clm-02-active-professional', 'clm-02-draft' })
    else true
  end

define TestClaimIsPharmacy:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-entered-in-error').isPharmacy()
        and not "Find Claim"('clm-02-active-institutional').isPharmacy()
    else true
  end

define TestClaimIsOral:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-preauthorization').isOral()
        and not "Find Claim"('clm-02-active-institutional').isOral()
    else true
  end

define TestClaimIsVision:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-predetermination').isVision()
        and not "Find Claim"('clm-02-active-institutional').isVision()
    else true
  end

/*
 * ExplanationOfBenefit status
 * Case 03 has seven explanations of benefit with the statuses, uses, types and subtypes of the claims
 * in case 02.
 */

define TestEOBIsActive:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-active-institutional').isActive()
        and not "Find ExplanationOfBenefit"('eob-03-cancelled').isActive()
        and not "Find ExplanationOfBenefit"('eob-03-draft').isActive()
        and not "Find ExplanationOfBenefit"('eob-03-entered-in-error').isActive()
    else true
  end

define TestEOBActive:
  case "Case"
    when '01-No-Claims' then not exists "Explanations Of Benefit".active()
    when '03-Explanation-Of-Benefit' then
      "HasExplanationOfBenefitKeys"(
        "Explanations Of Benefit".active(),
        { 'eob-03-active-institutional', 'eob-03-active-professional', 'eob-03-preauthorization', 'eob-03-predetermination' }
      )
    else true
  end

define TestEOBIsCancelled:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-cancelled').isCancelled()
        and not "Find ExplanationOfBenefit"('eob-03-active-institutional').isCancelled()
    else true
  end

define TestEOBIsDraft:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-draft').isDraft()
        and not "Find ExplanationOfBenefit"('eob-03-active-institutional').isDraft()
    else true
  end

define TestEOBIsEnteredInError:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-entered-in-error').isEnteredInError()
        and not "Find ExplanationOfBenefit"('eob-03-active-institutional').isEnteredInError()
    else true
  end

/*
 * ExplanationOfBenefit use
 */

define TestEOBIsClaim:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-active-institutional').isClaim()
        and not "Find ExplanationOfBenefit"('eob-03-preauthorization').isClaim()
        and not "Find ExplanationOfBenefit"('eob-03-predetermination').isClaim()
    else true
  end

define TestEOBClaims:
  case "Case"
    when '01-No-Claims' then not exists "Explanations Of Benefit".claims()
    when '03-Explanation-Of-Benefit' then
      "HasExplanationOfBenefitKeys"(
        "Explanations Of Benefit".claims(),
        { 'eob-03-active-institutional', 'eob-03-active-professional', 'eob-03-cancelled', 'eob-03-draft', 'eob-03-entered-in-error' }
      )
    else true
  end

define TestEOBIsPreauthorization:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-preauthorization').isPreauthorization()
        and not "Find ExplanationOfBenefit"('eob-03-active-institutional').isPreauthorization()
    else true
  end

define TestEOBIsPredetermination:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-predetermination').isPredetermination()
        and not "Find ExplanationOfBenefit"('eob-03-active-institutional').isPredetermination()
    else true
  end

/*
 * ExplanationOfBenefit type
 */

define TestEOBIsInstitutional:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-active-institutional').isInstitutional()
        and not "Find ExplanationOfBenefit"('eob-03-active-professional').isInstitutional()
    else true
  end

define TestEOBInstitutional:
  case "Case"
    when '01-No-Claims' then not exists "Explanations Of Benefit".institutional()
    when '03-Explanation-Of-Benefit' then
      "HasExplanationOfBenefitKeys"("Explanations Of Benefit".institutional(), { 'eob-03-active-institutional', 'eob-03-cancelled' })
    else true
  end

define TestEOBIsProfessional:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-active-professional').isProfessional()
        and not "Find ExplanationOfBenefit"('eob-03-active-institutional').isProfessional()
    else true
  end

define TestEOBProfessional:
  case "Case"
    when '01-No-Claims' then not exists "Explanations Of Benefit".professional()
    when '03-Explanation-Of-Benefit' then
      "HasExplanationOfBenefitKeys"("Explanations Of Benefit".professional(), { 'eob-03-active-professional', 'eob-03-draft' })
    else true
  end

define TestEOBIsPharmacy:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-entered-in-error').isPharmacy()
        and not "Find ExplanationOfBenefit"('eob-03-active-institutional').isPharmacy()
    else true
  end

define TestEOBIsOral:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-preauthorization').isOral()
        and not "Find ExplanationOfBenefit"('eob-03-active-institutional').isOral()
    else true
  end

define TestEOBIsVision:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-predetermination').isVision()
        and not "Find ExplanationOfBenefit"('eob-03-active-institutional').isVision()
    else true
  end

/*
 * Claim supporting information
 * Case 04 has a claim with admission type, discharge status and point of origin supporting info, claims
 * with only one of the last two, a claim whose discharge status has the base FHIR category `discharge`
 * (claiminformationcategory) rather than the CARIN Blue Button one,
 * and a claim with no supporting info.
 */

define TestDischargeStatus:
  case "Case"
    when '04-Claim-Details' then
      "Find Claim"('clm-04-supporting-info').dischargeStatus() ~ "NUBCPatientDischargeStatus"('01')
    else true
  end

define TestDischargeStatusMissing:
  case "Case"
    when '04-Claim-Details' then "Find Claim"('clm-04-point-of-origin-only').dischargeStatus() is null
    else true
  end

define TestDischargeStatusNoSupportingInfo:
  case "Case"
    when '04-Claim-Details' then "Find Claim"('clm-04-no-supporting-info').dischargeStatus() is null
    else true
  end

define TestDischargeStatusOtherSystem:
  case "Case"
    when '04-Claim-Details' then "Find Claim"('clm-04-category-other-system').dischargeStatus() is null
    else true
  end

define TestPointOfOrigin:
  case "Case"
    when '04-Claim-Details' then
      "Find Claim"('clm-04-supporting-info').pointOfOrigin() ~ "NUBCPointOfOrigin"('4')
    else true
  end

define TestPointOfOriginMissing:
  case "Case"
    when '04-Claim-Details' then "Find Claim"('clm-04-discharge-status-only').pointOfOrigin() is null
    else true
  end

define TestPointOfOriginNoSupportingInfo:
  case "Case"
    when '04-Claim-Details' then "Find Claim"('clm-04-no-supporting-info').pointOfOrigin() is null
    else true
  end

/*
 * Claim diagnosis and procedure type
 * Case 04's claim `clm-04-details` has diagnoses typed 1 principal, 2 admitting, 3 admitting and
 * principal, 4 principal from another code system, and 5 with no type; and procedures typed 1 primary,
 * 2 secondary, and 3 with no type.
 */

define TestIsPrincipalDiagnosis:
  case "Case"
    when '04-Claim-Details' then
      "Diagnosis Type"('clm-04-details', 1).isPrincipalDiagnosis()
        and "Diagnosis Type"('clm-04-details', 3).isPrincipalDiagnosis()
        and not "Diagnosis Type"('clm-04-details', 2).isPrincipalDiagnosis()
    else true
  end

define TestIsPrincipalDiagnosisOtherSystem:
  case "Case"
    when '04-Claim-Details' then not "Diagnosis Type"('clm-04-details', 4).isPrincipalDiagnosis()
    else true
  end

define TestIsPrincipalDiagnosisNoType:
  case "Case"
    when '04-Claim-Details' then not "Diagnosis Type"('clm-04-details', 5).isPrincipalDiagnosis()
    else true
  end

define TestIsAdmittingDiagnosis:
  case "Case"
    when '04-Claim-Details' then
      "Diagnosis Type"('clm-04-details', 2).isAdmittingDiagnosis()
        and "Diagnosis Type"('clm-04-details', 3).isAdmittingDiagnosis()
        and not "Diagnosis Type"('clm-04-details', 1).isAdmittingDiagnosis()
        and not "Diagnosis Type"('clm-04-details', 5).isAdmittingDiagnosis()
    else true
  end

define TestIsPrimaryProcedure:
  case "Case"
    when '04-Claim-Details' then
      "Procedure Type"('clm-04-details', 1).isPrimaryProcedure()
        and not "Procedure Type"('clm-04-details', 2).isPrimaryProcedure()
        and not "Procedure Type"('clm-04-details', 3).isPrimaryProcedure()
    else true
  end

define TestIsSecondaryProcedure:
  case "Case"
    when '04-Claim-Details' then
      "Procedure Type"('clm-04-details', 2).isSecondaryProcedure()
        and not "Procedure Type"('clm-04-details', 1).isSecondaryProcedure()
        and not "Procedure Type"('clm-04-details', 3).isSecondaryProcedure()
    else true
  end

/*
 * Institutional claim subtype (US Realm)
 */

define TestClaimIsInpatient:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-active-institutional').isInpatient()
        and not "Find Claim"('clm-02-cancelled').isInpatient()
        and not "Find Claim"('clm-02-active-professional').isInpatient()
    else true
  end

define TestClaimInpatient:
  case "Case"
    when '01-No-Claims' then not exists "Claims".inpatient()
    when '02-Claims' then "HasClaimKeys"("Claims".inpatient(), { 'clm-02-active-institutional' })
    else true
  end

define TestClaimIsOutpatient:
  case "Case"
    when '02-Claims' then
      "Find Claim"('clm-02-cancelled').isOutpatient()
        and not "Find Claim"('clm-02-active-institutional').isOutpatient()
        and not "Find Claim"('clm-02-active-professional').isOutpatient()
    else true
  end

define TestClaimOutpatient:
  case "Case"
    when '01-No-Claims' then not exists "Claims".outpatient()
    when '02-Claims' then "HasClaimKeys"("Claims".outpatient(), { 'clm-02-cancelled' })
    else true
  end

define TestEOBIsInpatient:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-active-institutional').isInpatient()
        and not "Find ExplanationOfBenefit"('eob-03-cancelled').isInpatient()
        and not "Find ExplanationOfBenefit"('eob-03-active-professional').isInpatient()
    else true
  end

define TestEOBInpatient:
  case "Case"
    when '01-No-Claims' then not exists "Explanations Of Benefit".inpatient()
    when '03-Explanation-Of-Benefit' then
      "HasExplanationOfBenefitKeys"("Explanations Of Benefit".inpatient(), { 'eob-03-active-institutional' })
    else true
  end

define TestEOBIsOutpatient:
  case "Case"
    when '03-Explanation-Of-Benefit' then
      "Find ExplanationOfBenefit"('eob-03-cancelled').isOutpatient()
        and not "Find ExplanationOfBenefit"('eob-03-active-institutional').isOutpatient()
    else true
  end

define TestEOBOutpatient:
  case "Case"
    when '01-No-Claims' then not exists "Explanations Of Benefit".outpatient()
    when '03-Explanation-Of-Benefit' then
      "HasExplanationOfBenefitKeys"("Explanations Of Benefit".outpatient(), { 'eob-03-cancelled' })
    else true
  end

/*
 * toServicedInterval
 * Case 04's claim `clm-04-details` has items serviced 1 on the date 2024-03-01, 2 over the period
 * 2024-03-01T08:00Z to 2024-03-05T10:00Z, 3 over a period from 2024-03-01T08:00Z with no end, and 4 with
 * no serviced element.
 */

// A serviced date is a day-precision interval of DateTime
define TestToServicedIntervalDate:
  case "Case"
    when '04-Claim-Details' then
      "Item Serviced"('clm-04-details', 1).toServicedInterval() = Interval[ToDateTime(@2024-03-01), ToDateTime(@2024-03-01)]
    else true
  end

// The date is converted with the timezone offset of the evaluation, so the boundaries are kept at least a
// day clear of it in any timezone
define TestToServicedIntervalDateDuringDay:
  case "Case"
    when '04-Claim-Details' then
      "Item Serviced"('clm-04-details', 1).toServicedInterval() during Interval[@2024-02-28T00:00:00.000Z, @2024-03-03T00:00:00.000Z]
    else true
  end

// A boundary with a time on the same day as the date can't be compared at day precision, so whether the
// date is during the interval is unknown. 2024-03-01T12:00Z is on 2024-03-01 in every timezone.
define TestToServicedIntervalDateDuringSameDayBoundary:
  case "Case"
    when '04-Claim-Details' then
      ("Item Serviced"('clm-04-details', 1).toServicedInterval() during Interval[@2024-03-01T12:00:00.000Z, @2024-03-03T00:00:00.000Z]) is null
    else true
  end

define TestToServicedIntervalPeriod:
  case "Case"
    when '04-Claim-Details' then
      "Item Serviced"('clm-04-details', 2).toServicedInterval() = Interval[@2024-03-01T08:00:00.000Z, @2024-03-05T10:00:00.000Z]
    else true
  end

define TestToServicedIntervalPeriodNoEnd:
  case "Case"
    when '04-Claim-Details' then
      start of "Item Serviced"('clm-04-details', 3).toServicedInterval() = @2024-03-01T08:00:00.000Z
        and "Item Serviced"('clm-04-details', 3).toServicedInterval().high is null
    else true
  end

define TestToServicedIntervalNull:
  case "Case"
    when '04-Claim-Details' then "Item Serviced"('clm-04-details', 4).toServicedInterval() is null
    else true
  end

/*
 * Invariants: these hold for whatever claims are loaded
 */

define TestClaimStatusInvariant:
  AllTrue("Claims" C return C.isActive() implies C.status = 'active')
    and Count("Claims".active()) = Count("Claims" C where C.status = 'active')

define TestClaimUseInvariant:
  AllTrue("Claims" C return C.isClaim() implies C.use = 'claim')
    and Count("Claims".claims()) = Count("Claims" C where C.use = 'claim')

define TestClaimTypeInvariant:
  AllTrue("Claims" C return not (C.isInstitutional() and C.isProfessional()))
    and AllTrue("Claims" C return not (C.isInpatient() and C.isOutpatient()))

/*
 * Combined result
 */

// True only if every test in this library is true, for use as the population criteria of a Cohort
// measure. It uses `and` rather than AllTrue(), which ignores nulls, so that a null test fails it.
// It must list each Test define; .claude/skills/cql/check_results.py checks this.
define _Passed:
  TestCaseData
    and TestClaimStatusDeclarations
    and TestExplanationOfBenefitStatusDeclarations
    and TestUseDeclarations
    and TestTypeDeclarations
    and TestSubTypeDeclarations
    and TestSupportingInfoTypeDeclarations
    and TestDiagnosisRoleDeclarations
    and TestDiagnosisTypeDeclarations
    and TestProcedureTypeDeclarations
    and TestPresentOnAdmissionDeclarations
    and TestPresentOnAdmissionOrClinicallyUndetermined
    and TestSupportPresentOnAdmissionOrClinicallyUndetermined
    and TestClaimIsActive
    and TestClaimActive
    and TestClaimActiveEmpty
    and TestClaimIsCancelled
    and TestClaimIsDraft
    and TestClaimIsEnteredInError
    and TestClaimIsClaim
    and TestClaimClaims
    and TestClaimIsPreauthorization
    and TestClaimIsPredetermination
    and TestClaimIsInstitutional
    and TestClaimIsInstitutionalOtherSystem
    and TestClaimIsInstitutionalMatchesAnyCoding
    and TestClaimInstitutional
    and TestClaimIsProfessional
    and TestClaimProfessional
    and TestClaimIsPharmacy
    and TestClaimIsOral
    and TestClaimIsVision
    and TestEOBIsActive
    and TestEOBActive
    and TestEOBIsCancelled
    and TestEOBIsDraft
    and TestEOBIsEnteredInError
    and TestEOBIsClaim
    and TestEOBClaims
    and TestEOBIsPreauthorization
    and TestEOBIsPredetermination
    and TestEOBIsInstitutional
    and TestEOBInstitutional
    and TestEOBIsProfessional
    and TestEOBProfessional
    and TestEOBIsPharmacy
    and TestEOBIsOral
    and TestEOBIsVision
    and TestDischargeStatus
    and TestDischargeStatusMissing
    and TestDischargeStatusNoSupportingInfo
    and TestDischargeStatusOtherSystem
    and TestPointOfOrigin
    and TestPointOfOriginMissing
    and TestPointOfOriginNoSupportingInfo
    and TestIsPrincipalDiagnosis
    and TestIsPrincipalDiagnosisOtherSystem
    and TestIsPrincipalDiagnosisNoType
    and TestIsAdmittingDiagnosis
    and TestIsPrimaryProcedure
    and TestIsSecondaryProcedure
    and TestClaimIsInpatient
    and TestClaimInpatient
    and TestClaimIsOutpatient
    and TestClaimOutpatient
    and TestEOBIsInpatient
    and TestEOBInpatient
    and TestEOBIsOutpatient
    and TestEOBOutpatient
    and TestToServicedIntervalDate
    and TestToServicedIntervalDateDuringDay
    and TestToServicedIntervalDateDuringSameDayBoundary
    and TestToServicedIntervalPeriod
    and TestToServicedIntervalPeriodNoEnd
    and TestToServicedIntervalNull
    and TestClaimStatusInvariant
    and TestClaimUseInvariant
    and TestClaimTypeInvariant
