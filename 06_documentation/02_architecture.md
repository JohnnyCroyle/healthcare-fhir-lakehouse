# Architecture and design

```mermaid
flowchart TD
 A[Synthea FHIR R4 JSON] --> B[Unity Catalog managed Bronze volume]
 B --> C[Silver Delta tables]
 C --> D[Clinical domain]
 C --> E[Financial domain]
 D --> F[Gold analytics - planned]
 E --> F
```

## Logical relationships
Patient to Encounter, Condition, Procedure, Observation and medication events. Observation to ObservationComponent by ObservationID. Claim to ClaimItem, ClaimDiagnosis, ClaimProcedure and ClaimSupportingInfo by ClaimID; child sequence keys are scoped to each claim. Claim to ExplanationOfBenefit by ClaimID (one-to-one in this sample only). EOB to EOBItem to EOBItemAdjudication by EOBID and item sequence. MedicationMaster uses coding system and medication code. Provider and organization references are resolved from source identifiers.

## Design decisions
Keep original source files; normalize repeated arrays to prevent fan-out; preserve source financial discrepancies rather than invent adjustments; use decimal monetary values; validate logical keys and references. Full-refresh CTAS is a lab pattern, not an incremental production pipeline. Gold, orchestration, PySpark transformations and production governance are future work.
