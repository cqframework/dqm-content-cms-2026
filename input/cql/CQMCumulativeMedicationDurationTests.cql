/*
@description: Tests for the CQMCumulativeMedicationDuration library.
@comment:

NOTE: This library is developed in the dqm-content-cms-2026 repository:
https://github.com/cqframework/dqm-content-cms-2026/blob/main/input/cql/CQMCumulativeMedicationDuration.cql

NOTE: This measure is currently released in MADiE:
https://madie.cms.gov/measures/6b2840d65b2a42e93507b952/edit/details/
*/
library CQMCumulativeMedicationDurationTests version '0.1.000-draft'

using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1'

include CQMCumulativeMedicationDuration version '0.2.000' called CMD

context Patient

/*
 * Helpers
 */

// The case is the test case label, the patient's first given name (e.g. 'example-1-a'). MADiE replaces
// the patient id with its own test case id when it runs a case, so the id can't identify the case.
define "Case": FHIRHelpers.ToString(First(Patient.name.given))

/*
# Example 1:
MedicationRequest 2 tabs 3x/day   #180/2
* dosage = 2
* frequency = 3x /day (i.e., repeats / period = day)
* supply = 180
* daysSupplied = 30 days
* refills = 2

derived daysSupplied = [supply (180) / ((dosage (2) x frequency (3))] = 30
daysSuppliedWithRefills = [supply (180) x (1 + refills (2)) / ((dosage (2) x frequency (3))] = 30 x 3 = 90 days
*/

/*
## Example 1a - boundsPeriod specified

## Example 1b - expectedSupplyDuration specified

## Example 1c - Calculated from dosing information
*/

/*
# Example 2:
MedicationDispense 2 tabs 3x/day #180/2*
* dosage = 2
* frequency = 3x /day (i.e., repeats / period = day)
* supply = 180
* daysSupplied = 30 days
* refills = n/a

derived daysSupplied = [supply (180) / ((dosage (2) x frequency (3))] = 30
*/

/*
## Example 2a - daysSupply Specified

## Example 2b - Calculated from dosing information
*/

/*
# Example 3:
MedicationRequest ½ tab 2x/day #30/2
* dosage = 1/2
* frequency = 2x /day (i.e., repeats / period = day)
* supply = 30
* daysSupplied = 30
* refills = 2

derived daysSupplied = [supply (30) / ((dosage (1/2) x frequency (2))] = 30
daysSuppliedWithRefills = [supply (30) x (1 + refills (2)) / ((dosage (1/2) x frequency (2) = 30 x 3 = 90 days
*/

/*
## Example 3a - boundsPeriod specified

## Example 3b - expectedSupplyDuration specified

## Example 3c - Calculated from dosing information
*/

/*4
# Example 4:
MedicationDispense ½ tab 2x/day #30/2*
* dosage = 1/2
* frequency = 2x /day (i.e., repeats / period = day)
* supply = 30
* daysSupplied = 30
* refills = n/a

derived daysSupplied = [supply (30) / ((dosage (1/2) x frequency (2))] = 30
*/

/*
## Example 4a - daysSupply Specified

## Example 4b - Calculated from dosing information
*/

/*
# Example 5:
MedicationRequest 5 ml 3x/day  #150 ml/0
* dosage = 5 ml
* frequency = 3x /day (i.e., repeats / period = day)
* supply = 150 ml
* daysSupplied = 10
* refills = 0

derived daysSupplied = [supply (150 ml) / ((dosage (5 ml) x frequency (3)) = 10 days
daysSuppliedWithRefills = [supply (150 ml) x (1 + refills (0)) / ((dosage (5 ml) x frequency (3)) = 10 days
*/

/*
# Example 6:
MedicationDispense 5 ml 3x/day  #150 ml/0*
* dosage = 5 ml
* frequency = 3x /day (i.e., repeats / period = day)
* supply = 150 ml
* daysSupplied = 10
* refills = n/a

* CMD calculated for “Medication, Dispensed” does not use the number of refills; rather, the days covered by each dispensing event must be retrieved and added.
*/

/*
# Example 7:
1 tab at 9am on Monday, Wednesday, and Friday #36
* dosage = 1
* timing.repeat.dayOfWeek = mon, wed, fri; timing.repeat.timeOfDay = 09:00
* frequency = 3x /week = 3/7 doses per day
* supply = 36
* refills = 0

derived daysSupplied = [supply (36) / ((dosage (1) x frequency (3/7))] = 84 days

## Example 7a - MedicationRequest
## Example 7b - MedicationDispense
*/

/*
# Example 8:
Variations of Example 7 that also specify frequency and period

## Example 8a - frequency 1 per 1 day, with dayOfWeek and timeOfDay
Timing does not allow frequency and period with dayOfWeek or timeOfDay, but if they are present,
the daily frequency still only applies on the given days of the week: 1 x 3/7 = 3/7 doses per day,
36 / 3/7 = 84 days

## Example 8b - frequency 3 per 1 week, with dayOfWeek
The frequency already covers the days of the week, so it is not scaled again: 3/7 doses per day,
36 / 3/7 = 84 days
*/

/*
# Example 9:
Default handling of doses per day

## Example 9a - no frequency, period, or timeOfDay (when = HS)
Defaults to 1 dose per day: 30 / 1 = 30 days

## Example 9b - MedicationDispense, timeOfDay = 08:00, 20:00 (no frequency or period)
2 doses per day: 60 / 2 = 30 days

## Example 9c - frequency = 2 (no period)
Period defaults to 1 day, 2 doses per day: 60 / 2 = 30 days
*/

/*
# Example 10:
Doses per day from timing.repeat.when and timing.code

## Example 10a - when = CM, CV (breakfast and dinner)
2 doses per day: 60 / 2 = 30 days

## Example 10b - MedicationDispense, when = C (with meals)
3 doses per day: 90 / 3 = 30 days

## Example 10c - when = MORN, EVE (EventTiming code system)
2 doses per day: 60 / 2 = 30 days

## Example 10d - timing.code = BID (no repeat)
2 doses per day: 60 / 2 = 30 days

## Example 10e - timing.code = SNOMED CT 229798009 Three times daily (no repeat)
3 doses per day: 90 / 3 = 30 days

## Example 10f - MedicationDispense, timing.code = QOD (no repeat)
0.5 doses per day: 15 / 0.5 = 30 days

## Example 10g - timing.code with an unrecognized local coding and QID
The local coding is ignored, 4 doses per day: 120 / 4 = 30 days

## Example 10h - timing.code = BID, dayOfWeek = mon, wed, fri
2 x 3/7 = 6/7 doses per day: 36 / (6/7) = 42 days

# Example 11:
Converting expectedSupplyDuration and daysSupply to days (toDays). Each example uses
timing.code = BID with a quantity that would give a different result, so the
supply duration is shown to take precedence over the quantity-based calculation.

## Example 11a - expectedSupplyDuration = 4 wk (UCUM), 2 refills
4 x 7 = 28 days per dispense, x (1 + 2) = 84 days

## Example 11b - expectedSupplyDuration = 1 mo (UCUM), no refills
A month is assumed to be 30 days: 30 days

## Example 11c - MedicationDispense, daysSupply = 2 wk (UCUM)
2 x 7 = 14 days

## Example 11d - MedicationDispense, daysSupply = 30 with free-text unit 'days' (no system)
30 days

## Example 11e - MedicationDispense, daysSupply = 72 h (UCUM)
72 / 24 = 3 days

## Example 11f - expectedSupplyDuration in a valid UCUM unit that toDays doesn't handle (2 'ms')
toDays returns null (with a CMDLogic.ToDays.UnknownUnit warning), so the duration
is calculated from quantity: 60 / 2 = 30 days

# Example 12:
Doses specified as a doseRange. The high of the range is used as the dose; a doseRange
with no high cannot be used to calculate a duration from quantity.

## Example 12a - doseRange 1-2 tab, BID
2 tab x 2 = 4 per day: 120 / 4 = 30 days

## Example 12b - MedicationDispense, doseRange 1-2 tab, BID
2 tab x 2 = 4 per day: 120 / 4 = 30 days

## Example 12c - doseRange with no high, BID, boundsPeriod 2020-06-26 to 2020-07-25
The duration cannot be calculated from quantity, so the boundsPeriod is used: 30 days

## Example 12d - MedicationDispense, doseRange with no high, BID, daysSupply 30 d
The daysSupply is used: 30 days

# Example 13:
MedicationAdministration, using the (illustrative) therapeutic duration of 14 days,
anchored to the start of effective[x].

## Example 13a - effectiveDateTime 2020-06-26
Interval[2020-06-26, 2020-07-09]: 14 days

## Example 13b - effectivePeriod 2020-06-26 to 2020-06-27
Interval[2020-06-26, 2020-07-09]: 14 days

# Example 14:
Rolling out dispense intervals that are not provided in date order.

## Example 14a - two dispenses (2020-05-01 for 30 days, 2020-02-01 for 28 days) and a request (2020-02-01, 28 days)
The dispenses are sorted before rolling out, so they remain at [2020-02-01, 2020-02-28] and
[2020-05-01, 2020-05-30], and the request overlaps the first: 28 + 30 = 58 days.
(Without sorting, the February dispense would be rolled out to [2020-05-31, 2020-06-27]: 86 days.)

## Example 14b - two dispenses with the same date (2020-06-01) and days supply (30 days)
Both dispense periods are [2020-06-01, 2020-06-30], and both are kept, so the second is
rolled out to [2020-07-01, 2020-07-30]: CumulativeMedicationDuration is 60 days.
CumulativeDuration collapses (rather than rolls out) the periods, so it is 30 days.
*/

define Prescriptions: [MedicationRequest]
define Dispenses: [MedicationDispense]
define Administrations: [MedicationAdministration]

define PrescriptionDosesPerDay:
  Prescriptions P
    return all (singleton from P.dosageInstruction).timing.dosesPerDay()

define DispenseDosesPerDay:
  Dispenses D
    return all (singleton from D.dosageInstruction).timing.dosesPerDay()

define PrescriptionPeriods:
  Prescriptions P
    return all P.medicationRequestPeriod()

define DispensePeriods:
  Dispenses D
    return all D.medicationDispensePeriod()

define AdministrationPeriods:
  Administrations A
    return all A.medicationAdministrationPeriod()

define RolledOutDispensePeriods:
  DispensePeriods.rolloutIntervals()

define CumulativeDuration:
  (PrescriptionPeriods union DispensePeriods union AdministrationPeriods).cumulativeDuration()

define CumulativeMedicationDuration:
  (Prescriptions union Dispenses).cumulativeMedicationDuration()

/*
 * Tests: the expected results of each case (Parameters-expected-results.json in its folder)
 */

define TestCumulativeDuration:
  case "Case"
    when 'example-1-a' then CumulativeDuration = 90
    when 'example-1-b' then CumulativeDuration = 90
    when 'example-1-c' then CumulativeDuration = 90
    when 'example-2-a' then CumulativeDuration = 30
    when 'example-2-b' then CumulativeDuration = 30
    when 'example-3-a' then CumulativeDuration = 90
    when 'example-3-b' then CumulativeDuration = 90
    when 'example-3-c' then CumulativeDuration = 90
    when 'example-4-a' then CumulativeDuration = 30
    when 'example-4-b' then CumulativeDuration = 30
    when 'example-5' then CumulativeDuration = 10
    when 'example-6' then CumulativeDuration = 10
    when 'example-7-a' then CumulativeDuration = 84
    when 'example-7-b' then CumulativeDuration = 84
    when 'example-8-a' then CumulativeDuration = 84
    when 'example-8-b' then CumulativeDuration = 84
    when 'example-9-a' then CumulativeDuration = 30
    when 'example-9-b' then CumulativeDuration = 30
    when 'example-9-c' then CumulativeDuration = 30
    when 'example-10-a' then CumulativeDuration = 30
    when 'example-10-b' then CumulativeDuration = 30
    when 'example-10-c' then CumulativeDuration = 30
    when 'example-10-d' then CumulativeDuration = 30
    when 'example-10-e' then CumulativeDuration = 30
    when 'example-10-f' then CumulativeDuration = 30
    when 'example-10-g' then CumulativeDuration = 30
    when 'example-10-h' then CumulativeDuration = 42
    when 'example-11-a' then CumulativeDuration = 84
    when 'example-11-b' then CumulativeDuration = 30
    when 'example-11-c' then CumulativeDuration = 14
    when 'example-11-d' then CumulativeDuration = 30
    when 'example-11-e' then CumulativeDuration = 3
    when 'example-11-f' then CumulativeDuration = 30
    when 'example-12-a' then CumulativeDuration = 30
    when 'example-12-b' then CumulativeDuration = 30
    when 'example-12-c' then CumulativeDuration = 30
    when 'example-12-d' then CumulativeDuration = 30
    when 'example-13-a' then CumulativeDuration = 14
    when 'example-13-b' then CumulativeDuration = 14
    when 'example-14-a' then CumulativeDuration = 58
    when 'example-14-b' then CumulativeDuration = 30
    else true
  end

define TestCumulativeMedicationDuration:
  case "Case"
    when 'example-14-a' then CumulativeMedicationDuration = 58
    when 'example-14-b' then CumulativeMedicationDuration = 60
    else true
  end

define _Passed:
  TestCumulativeDuration
    and TestCumulativeMedicationDuration
