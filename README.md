# Healthcare FHIR Lakehouse — Silver milestone
December 2, 2026 | Personal Databricks Free Edition lab | Synthetic Synthea FHIR R4

## Status
21 Silver tables; 522,514 expected rows. Gold intentionally not built.
19 of 21 Silver table definitions recovered from successful query history, including original Claim ALTER/MERGE. EOBItem and EOBItemAdjudication remain reconstructed reference scripts. This is NOT a tested clean rebuild. Verify column values and types against live tables before running. Do not run CREATE OR REPLACE against your working tables until reviewed; use a separate test schema and change all target/dependency references. No live Databricks access was available.

## Build order
1. Run setup in a SQL notebook (add %sql only in Python notebooks).
2. Upload extracted Synthea JSON into `/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/`. Data not bundled.
3. Run Bronze inventory. Optional raw Delta script was not confirmed executed; Silver reads the volume directly.
4. Run numbered Silver scripts in order. Medication is built before MedicationRequest, then MedicationMaster. Run 14a_ClaimPrescription.sql immediately after 14_Claim.sql to replay the original ALTER/MERGE. MedicationMaster uses the final MedicationRequest rather than the original intermediate version; verify equivalence.
5. Run quality checks and compare to the milestone. Export live DDL using the Python helper; this captures actual schemas, not original transformations.

## Query history
The 07_query_history directory preserves all 142 exported statements in chronological order (failed statements commented out), and successful SELECT queries separately. The export ends after the EOB header reconciliation, so the final two table definitions are not recovered. Historical queries are not a runnable pipeline.

## Inventory
| Table | Expected rows | Logical key |
|---|---:|---|
| Patient | 112 | PatientID |
| Encounter | 7,548 | EncounterID |
| Provider | 280 | ProviderID |
| Organization | 280 | OrganizationID |
| Location | 281 | LocationID |
| Condition | 4,017 | ConditionID |
| Procedure | 19,245 | ProcedureID |
| Observation | 60,184 | ObservationID |
| ObservationComponent | 25,622 | ObservationID, ComponentSequence |
| Medication | 3,188 | MedicationID |
| MedicationRequest | 6,468 | MedicationRequestID |
| MedicationMaster | 139 | CodingSystem, MedicationCode |
| MedicationAdministration | 3,188 | MedicationAdministrationID |
| Claim | 14,016 | ClaimID |
| ClaimItem | 48,984 | ClaimID, ItemSequence |
| ClaimDiagnosis | 4,017 | ClaimID, DiagnosisSequence |
| ClaimProcedure | 19,245 | ClaimID, ProcedureSequence |
| ClaimSupportingInfo | 11,706 | ClaimID, InformationSequence |
| ExplanationOfBenefit | 14,016 | EOBID |
| EOBItem | 48,984 | EOBID, ItemSequence |
| EOBItemAdjudication | 230,994 | EOBID, ItemSequence, AdjudicationSequence |

## Financial findings
Medical claims: 7,548; all claim totals and EOB payments match adjudication at claim-level cent rounding. 1,141 EOB submitted header discrepancies totaling $2,326,048.90. Preserve source values. Pharmacy: 6,468 claims, $602,821.95 billed, zero aggregate reported payments, no adjudication detail; do not infer denial. Adjudication payment sum $17,023,715.89 vs header $17,023,715.20 due to rounding level. Payment dates absent. Gold not implemented.

## Limitations
Logical keys are validated, not enforced constraints. First coding/array selections are dataset-specific. Full regression, cardinality, currency, line-level comparisons and clean rebuild remain outstanding. Condition count based on source inventory. Do not use synthetic results as production evidence. No production PHI included.
