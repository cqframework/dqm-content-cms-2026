/*
@description: Tests for the USQualityCoreCommon library
@comment: Each test expression is named `Test...` and evaluates to `true` when the test passes.

Every USQualityCoreCommon function reads an extension value with `as`, or calls toActivityExtent(), which does.
That works on retrieved data, which is what measures pass in, but MADiE's engine (cql-execution) can't do it
for a value built in CQL (https://github.com/cqframework/cql-execution/issues/391). So the tests read their
resources from patient data, by key: `input/tests/USQualityCoreCommonTests/<patient id>/`, one folder per case
(see the README there). Patient ids are GUIDs, as MADiE expects, so each case is identified by its label, the
patient's given name, and resources by a readable key in an identifier, since MADiE replaces resource ids.
The tests are case tests, `true` for any case they don't cover.

The data conforms to the US Quality Core 0.5.0 profiles, since a retrieve is expected to return conforming
data. So the extensions a profile requires (such as `recorded` on ProcedureNotDone) are always present, and
only the optional ones (`recorded` on Procedure, `notDoneValueSet`, `presentOnAdmission`, and the
FamilyMemberHistory condition extensions) are also tested absent.

Each negation profile has two resources: `<key>-value-set`, whose code is only a notDoneValueSet extension
(the negated activity extent is the value set), and `<key>-code`, whose code has a coding (the extent is the
CodeableConcept). The `...Extent()` functions call CQMConcepts' toActivityExtent(), which CQMConceptsTests
tests in detail (codeOptions, versions, nulls); these tests check that each function reads the right element.

NOTE: This library is developed in the dqm-content-cms-2026 repository:
https://github.com/cqframework/dqm-content-cms-2026/blob/main/input/cql/CQMUSQualityCoreCommonTests.cql

NOTE: This measure is currently released in MADiE:
https://madie.cms.gov/measures/6b284ced5b2a42e93507b972/edit/details/
*/
library CQMUSQualityCoreCommonTests version '0.1.000'

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1'

include CQMUSQualityCoreCommon version '0.1.000'

codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "LOINC": 'http://loinc.org'
codesystem "CVX": 'http://hl7.org/fhir/sid/cvx'
codesystem "RXNORM": 'http://www.nlm.nih.gov/research/umls/rxnorm'

code "Procedure refused": '183944003' from "SNOMEDCT"
code "Education": '409073007' from "SNOMEDCT"
code "Spine board": '156009' from "SNOMEDCT"
code "Influenza vaccine": '140' from "CVX"
code "Amlodipine 5 MG Oral Tablet": '197361' from "RXNORM"
code "Systolic blood pressure": '8480-6' from "LOINC"
code "Appendectomy": '80146002' from "SNOMEDCT"
code "Ambulatory surgery": '110468005' from "SNOMEDCT"
code "Severe": '24484000' from "SNOMEDCT"
code "Hypertensive disorder": '38341003' from "SNOMEDCT"
code "Asthma": '195967001' from "SNOMEDCT"
code "Diabetes mellitus type 2": '44054006' from "SNOMEDCT"
code "Myocardial infarction": '22298006' from "SNOMEDCT"

context Patient

/*
 * Patient data helpers
 */

// The case is the test case label, which is the patient's given name
define "Case": FHIRHelpers.ToString(First(Patient.name.given))

// The key of a resource: the value of its identifier with the system
// http://madie.cms.gov/fhir/NamingSystem/<type>-identifiers, <type> the resource type in lowercase. It takes
// the identifiers rather than the resource, so that one function serves every resource type.
define function "Key"(resourceType String, identifiers List<FHIR.Identifier>):
  singleton from (
    identifiers I
      where I.system = 'http://madie.cms.gov/fhir/NamingSystem/' + Lower(resourceType) + '-identifiers'
      return I.value.value
  )

define "Accessors Case": "Case" = '01-Accessors'

define function "Find CommunicationNotDone"(key String):
  singleton from ( [USQualityCore.CommunicationNotDone] R where "Key"('Communication', R.identifier) = key )

define function "Find DeviceNotRequested"(key String):
  singleton from ( [USQualityCore.DeviceNotRequested] R where "Key"('DeviceRequest', R.identifier) = key )

define function "Find ImmunizationNotDone"(key String):
  singleton from ( [USQualityCore.ImmunizationNotDone] R where "Key"('Immunization', R.identifier) = key )

define function "Find MedicationAdministrationNotDone"(key String):
  singleton from ( [USQualityCore.MedicationAdministrationNotDone] R where "Key"('MedicationAdministration', R.identifier) = key )

define function "Find MedicationDispenseDeclined"(key String):
  singleton from ( [USQualityCore.MedicationDispenseDeclined] R where "Key"('MedicationDispense', R.identifier) = key )

define function "Find MedicationNotRequested"(key String):
  singleton from ( [USQualityCore.MedicationNotRequested] R where "Key"('MedicationRequest', R.identifier) = key )

define function "Find ObservationCancelled"(key String):
  singleton from ( [USQualityCore.ObservationCancelled] R where "Key"('Observation', R.identifier) = key )

define function "Find ProcedureNotDone"(key String):
  singleton from ( [USQualityCore.ProcedureNotDone] R where "Key"('Procedure', R.identifier) = key )

define function "Find Procedure"(key String):
  singleton from ( [USQualityCore.Procedure] R where "Key"('Procedure', R.identifier) = key )

define function "Find ServiceNotRequested"(key String):
  singleton from ( [USQualityCore.ServiceNotRequested] R where "Key"('ServiceRequest', R.identifier) = key )

define function "Find TaskRejected"(key String):
  singleton from ( [USQualityCore.TaskRejected] R where "Key"('Task', R.identifier) = key )

define "Diagnosed Encounter": singleton from ( [USQualityCore.Encounter] R where "Key"('Encounter', R.identifier) = 'enc-01' )

define "Family Member History":
  singleton from ( [USQualityCore.FamilyMemberHistory] R where "Key"('FamilyMemberHistory', R.identifier) = 'fmh-01' )

/*
 * Expected values
 */

// The value set every `-value-set` resource's notDoneValueSet extension references
define "Negated Value Set URL": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1582'

// The recorded extension value of every resource that has one
define "Recorded": @2026-03-01T10:00:00.000Z

// True if the negated activity extent is the value set referenced by the notDoneValueSet extension
define function "Is Negated Value Set"(extent Choice<FHIR.CodeableConcept, System.ValueSet>):
  extent is System.ValueSet
    and (extent as System.ValueSet).id = "Negated Value Set URL"

// True if the negated activity extent is the CodeableConcept, with the given code
define function "Is Negated Code"(extent Choice<FHIR.CodeableConcept, System.ValueSet>, code System.Code):
  extent is FHIR.CodeableConcept
    and (extent as FHIR.CodeableConcept) ~ code

/*
 * CommunicationNotDone: recorded, topicExtent
 */

define TestCommunicationNotDoneRecorded:
  case "Case"
    when '01-Accessors' then "Find CommunicationNotDone"('comm-nd-value-set').recorded() = "Recorded"
    else true
  end

define TestCommunicationNotDoneTopicExtentValueSet:
  case "Case"
    when '01-Accessors' then "Is Negated Value Set"("Find CommunicationNotDone"('comm-nd-value-set').topicExtent())
    else true
  end

define TestCommunicationNotDoneTopicExtentCode:
  case "Case"
    when '01-Accessors' then "Is Negated Code"("Find CommunicationNotDone"('comm-nd-code').topicExtent(), "Education")
    else true
  end

/*
 * DeviceNotRequested: doNotPerformReason, doNotPerform, codeExtent
 */

define TestDeviceNotRequestedDoNotPerformReason:
  case "Case"
    when '01-Accessors' then "Find DeviceNotRequested"('dev-nr-value-set').doNotPerformReason() ~ "Procedure refused"
    else true
  end

// doNotPerform is a modifier extension (the R5 DeviceRequest.doNotPerform element), fixed to true by the profile
define TestDeviceNotRequestedDoNotPerform:
  case "Case"
    when '01-Accessors' then "Find DeviceNotRequested"('dev-nr-value-set').doNotPerform() = true
    else true
  end

define TestDeviceNotRequestedCodeExtentValueSet:
  case "Case"
    when '01-Accessors' then "Is Negated Value Set"("Find DeviceNotRequested"('dev-nr-value-set').codeExtent())
    else true
  end

define TestDeviceNotRequestedCodeExtentCode:
  case "Case"
    when '01-Accessors' then "Is Negated Code"("Find DeviceNotRequested"('dev-nr-code').codeExtent(), "Spine board")
    else true
  end

/*
 * FamilyMemberHistory condition: abatement, severity
 */

define function "Family Member Condition"(code System.Code):
  singleton from ( "Family Member History".condition C where C.code ~ code )

define TestFamilyMemberHistoryAbatementDate:
  case "Case"
    when '01-Accessors' then
      "Family Member Condition"("Hypertensive disorder").abatement() is FHIR.date
        and ("Family Member Condition"("Hypertensive disorder").abatement() as FHIR.date) = @2020-05-01
    else true
  end

define TestFamilyMemberHistoryAbatementBoolean:
  case "Case"
    when '01-Accessors' then
      "Family Member Condition"("Asthma").abatement() is FHIR.boolean
        and ("Family Member Condition"("Asthma").abatement() as FHIR.boolean) = true
    else true
  end

// FHIRHelpers converts the UCUM unit `a` to the calendar unit `year`, so the comparison is with `45 years`:
// `45 'a'` would compare as null (a UCUM and a calendar duration don't compare)
define TestFamilyMemberHistoryAbatementAge:
  case "Case"
    when '01-Accessors' then
      "Family Member Condition"("Diabetes mellitus type 2").abatement() is FHIR.Age
        and ("Family Member Condition"("Diabetes mellitus type 2").abatement() as FHIR.Age) = 45 years
    else true
  end

define TestFamilyMemberHistoryAbatementNone:
  case "Case"
    when '01-Accessors' then "Family Member Condition"("Myocardial infarction").abatement() is null
    else true
  end

define TestFamilyMemberHistorySeverity:
  case "Case"
    when '01-Accessors' then "Family Member Condition"("Hypertensive disorder").severity() ~ "Severe"
    else true
  end

define TestFamilyMemberHistorySeverityNone:
  case "Case"
    when '01-Accessors' then "Family Member Condition"("Asthma").severity() is null
    else true
  end

/*
 * ImmunizationNotDone: vaccineCodeExtent
 */

define TestImmunizationNotDoneVaccineCodeExtentValueSet:
  case "Case"
    when '01-Accessors' then "Is Negated Value Set"("Find ImmunizationNotDone"('imm-nd-value-set').vaccineCodeExtent())
    else true
  end

define TestImmunizationNotDoneVaccineCodeExtentCode:
  case "Case"
    when '01-Accessors' then "Is Negated Code"("Find ImmunizationNotDone"('imm-nd-code').vaccineCodeExtent(), "Influenza vaccine")
    else true
  end

/*
 * MedicationAdministrationNotDone: recorded, medicationExtent
 */

define TestMedicationAdministrationNotDoneRecorded:
  case "Case"
    when '01-Accessors' then "Find MedicationAdministrationNotDone"('mad-nd-value-set').recorded() = "Recorded"
    else true
  end

define TestMedicationAdministrationNotDoneMedicationExtentValueSet:
  case "Case"
    when '01-Accessors' then
      "Is Negated Value Set"("Find MedicationAdministrationNotDone"('mad-nd-value-set').medicationExtent())
    else true
  end

define TestMedicationAdministrationNotDoneMedicationExtentCode:
  case "Case"
    when '01-Accessors' then
      "Is Negated Code"("Find MedicationAdministrationNotDone"('mad-nd-code').medicationExtent(), "Amlodipine 5 MG Oral Tablet")
    else true
  end

/*
 * MedicationDispenseDeclined: recorded, medicationExtent
 */

define TestMedicationDispenseDeclinedRecorded:
  case "Case"
    when '01-Accessors' then "Find MedicationDispenseDeclined"('mdd-value-set').recorded() = "Recorded"
    else true
  end

define TestMedicationDispenseDeclinedMedicationExtentValueSet:
  case "Case"
    when '01-Accessors' then "Is Negated Value Set"("Find MedicationDispenseDeclined"('mdd-value-set').medicationExtent())
    else true
  end

define TestMedicationDispenseDeclinedMedicationExtentCode:
  case "Case"
    when '01-Accessors' then
      "Is Negated Code"("Find MedicationDispenseDeclined"('mdd-code').medicationExtent(), "Amlodipine 5 MG Oral Tablet")
    else true
  end

/*
 * MedicationNotRequested: medicationExtent
 */

define TestMedicationNotRequestedMedicationExtentValueSet:
  case "Case"
    when '01-Accessors' then "Is Negated Value Set"("Find MedicationNotRequested"('mnr-value-set').medicationExtent())
    else true
  end

define TestMedicationNotRequestedMedicationExtentCode:
  case "Case"
    when '01-Accessors' then
      "Is Negated Code"("Find MedicationNotRequested"('mnr-code').medicationExtent(), "Amlodipine 5 MG Oral Tablet")
    else true
  end

/*
 * ObservationCancelled: notDoneReason, codeExtent
 */

define TestObservationCancelledNotDoneReason:
  case "Case"
    when '01-Accessors' then "Find ObservationCancelled"('obs-canc-value-set').notDoneReason() ~ "Procedure refused"
    else true
  end

define TestObservationCancelledCodeExtentValueSet:
  case "Case"
    when '01-Accessors' then "Is Negated Value Set"("Find ObservationCancelled"('obs-canc-value-set').codeExtent())
    else true
  end

define TestObservationCancelledCodeExtentCode:
  case "Case"
    when '01-Accessors' then "Is Negated Code"("Find ObservationCancelled"('obs-canc-code').codeExtent(), "Systolic blood pressure")
    else true
  end

/*
 * Procedure: recorded (optional in the profile)
 */

define TestProcedureRecorded:
  case "Case"
    when '01-Accessors' then "Find Procedure"('proc-recorded').recorded() = "Recorded"
    else true
  end

define TestProcedureRecordedNone:
  case "Case"
    when '01-Accessors' then
      "Find Procedure"('proc-not-recorded') is not null
        and "Find Procedure"('proc-not-recorded').recorded() is null
    else true
  end

/*
 * ProcedureNotDone: recorded, codeExtent
 */

define TestProcedureNotDoneRecorded:
  case "Case"
    when '01-Accessors' then "Find ProcedureNotDone"('proc-nd-value-set').recorded() = "Recorded"
    else true
  end

define TestProcedureNotDoneCodeExtentValueSet:
  case "Case"
    when '01-Accessors' then "Is Negated Value Set"("Find ProcedureNotDone"('proc-nd-value-set').codeExtent())
    else true
  end

define TestProcedureNotDoneCodeExtentCode:
  case "Case"
    when '01-Accessors' then "Is Negated Code"("Find ProcedureNotDone"('proc-nd-code').codeExtent(), "Appendectomy")
    else true
  end

/*
 * ServiceNotRequested: reasonRefused, codeExtent
 */

// The profile's reasonRefused slice is the doNotPerformReason extension
define TestServiceNotRequestedReasonRefused:
  case "Case"
    when '01-Accessors' then "Find ServiceNotRequested"('snr-value-set').reasonRefused() ~ "Procedure refused"
    else true
  end

define TestServiceNotRequestedCodeExtentValueSet:
  case "Case"
    when '01-Accessors' then "Is Negated Value Set"("Find ServiceNotRequested"('snr-value-set').codeExtent())
    else true
  end

define TestServiceNotRequestedCodeExtentCode:
  case "Case"
    when '01-Accessors' then "Is Negated Code"("Find ServiceNotRequested"('snr-code').codeExtent(), "Ambulatory surgery")
    else true
  end

/*
 * TaskRejected: codeExtent
 */

define TestTaskRejectedCodeExtentValueSet:
  case "Case"
    when '01-Accessors' then "Is Negated Value Set"("Find TaskRejected"('task-rej-value-set').codeExtent())
    else true
  end

// The task-code code system is built with a Code selector: MADiE may not support a codesystem declaration for it
define TestTaskRejectedCodeExtentCode:
  case "Case"
    when '01-Accessors' then
      "Is Negated Code"(
        "Find TaskRejected"('task-rej-code').codeExtent(),
        Code { code: 'fulfill', system: 'http://hl7.org/fhir/CodeSystem/task-code' }
      )
    else true
  end

/*
 * Encounter diagnosis: presentOnAdmission
 */

define function "Diagnosis"(rank Integer):
  singleton from ( "Diagnosed Encounter".diagnosis D where D.rank = rank )

define TestPresentOnAdmission:
  case "Case"
    when '01-Accessors' then
      "Diagnosis"(1).presentOnAdmission()
        ~ Code { code: 'Y', system: 'https://www.cms.gov/Medicare/Medicare-Fee-for-Service-Payment/HospitalAcqCond/Coding' }
    else true
  end

define TestPresentOnAdmissionNone:
  case "Case"
    when '01-Accessors' then "Diagnosis"(2) is not null and "Diagnosis"(2).presentOnAdmission() is null
    else true
  end

/*
 * Combined result
 */

// True only if every test in this library is true, for use as the population criteria of a Cohort
// measure. It uses `and` rather than AllTrue(), which ignores nulls, so that a null test fails it.
// It must list each Test define; .claude/skills/cql/check_results.py checks this.
define _Passed:
  TestCommunicationNotDoneRecorded
    and TestCommunicationNotDoneTopicExtentValueSet
    and TestCommunicationNotDoneTopicExtentCode
    and TestDeviceNotRequestedDoNotPerformReason
    and TestDeviceNotRequestedDoNotPerform
    and TestDeviceNotRequestedCodeExtentValueSet
    and TestDeviceNotRequestedCodeExtentCode
    and TestFamilyMemberHistoryAbatementDate
    and TestFamilyMemberHistoryAbatementBoolean
    and TestFamilyMemberHistoryAbatementAge
    and TestFamilyMemberHistoryAbatementNone
    and TestFamilyMemberHistorySeverity
    and TestFamilyMemberHistorySeverityNone
    and TestImmunizationNotDoneVaccineCodeExtentValueSet
    and TestImmunizationNotDoneVaccineCodeExtentCode
    and TestMedicationAdministrationNotDoneRecorded
    and TestMedicationAdministrationNotDoneMedicationExtentValueSet
    and TestMedicationAdministrationNotDoneMedicationExtentCode
    and TestMedicationDispenseDeclinedRecorded
    and TestMedicationDispenseDeclinedMedicationExtentValueSet
    and TestMedicationDispenseDeclinedMedicationExtentCode
    and TestMedicationNotRequestedMedicationExtentValueSet
    and TestMedicationNotRequestedMedicationExtentCode
    and TestObservationCancelledNotDoneReason
    and TestObservationCancelledCodeExtentValueSet
    and TestObservationCancelledCodeExtentCode
    and TestProcedureRecorded
    and TestProcedureRecordedNone
    and TestProcedureNotDoneRecorded
    and TestProcedureNotDoneCodeExtentValueSet
    and TestProcedureNotDoneCodeExtentCode
    and TestServiceNotRequestedReasonRefused
    and TestServiceNotRequestedCodeExtentValueSet
    and TestServiceNotRequestedCodeExtentCode
    and TestTaskRejectedCodeExtentValueSet
    and TestTaskRejectedCodeExtentCode
    and TestPresentOnAdmission
    and TestPresentOnAdmissionNone
