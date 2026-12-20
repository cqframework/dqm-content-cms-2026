/*
@description: Supplemental data elements for use in digital quality measure specifications in CMS programs

NOTE: This library is developed in the dqm-content-cms-2026 repository:
https://github.com/cqframework/dqm-content-cms-2026/blob/main/input/cql/SupplementalDataElements.cql

NOTE: This library is released in MADiE:
https://madie.cms.gov/cql-libraries/6b2227eec637ab95a77a741f/edit/details
*/
library SupplementalDataElements version '6.2.000'

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCommon

codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Ethnicity": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.837'
valueset "Federal Administrative Sex": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1021.121'
valueset "Payer Type": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.3591'
valueset "Race": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.836'

code "Male (finding)": '248153007' from "SNOMEDCT" display 'Male (finding)'
code "Female (finding)": '248152002' from "SNOMEDCT" display 'Female (finding)'

parameter "Measurement Period" Interval<DateTime>default Interval[@2026-01-01T00:00:00.000, @2027-01-01T00:00:00.000 )

context Patient

define "SDE Ethnicity":
  (Patient.ethnicity()) E
    return FHIR.CodeableConcept {
      coding: ({ E.ombCategory } union E.detailed) C where C is not null,
      text: E.text
    }

define "SDE Payer":
  [USQualityCore.Coverage: type in "Payer Type"] Payer
    where Payer.period is null or Payer.period overlaps "Measurement Period"
    return {
      code: Payer.type,
      period: Payer.period
    }

define "SDE Race":
  (Patient.race()) R
    return FHIR.CodeableConcept {
      coding: R.ombCategory union R.detailed,
      text: R.text
    }

define "SDE Sex":
  case
    when Patient.sex() = '248153007' then "Male (finding)"
    when Patient.sex() = '248152002' then "Female (finding)"
    else null
  end

define "SDE Title 38 Veteran Status":
  Patient.cmsTitle38VeteranStatus().indicator

/*
@description: Returns the [CMS Title 38 Veteran Status](http://ecqi.healthit.gov/fhir/qmd/StructureDefinition/cms-title38VeteranStatus) extension
@comment: This function is defined in the CMSQMDCommon library and will be accessible from there once the IG is published
*/
define fluent function cmsTitle38VeteranStatus(patient USQualityCore.Patient):
  (singleton from (patient.extension E where E.url.value = 'http://ecqi.healthit.gov/fhir/qmd/StructureDefinition/cms-title38VeteranStatus')) E
    return {
      indicator: (singleton from (E.extension S where S.url.value = 'indicator')).value as FHIR.CodeableConcept,
      recorded: (singleton from (E.extension S where S.url.value = 'recorded')).value as FHIR.dateTime
    }
