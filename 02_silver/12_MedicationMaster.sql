-- Recovered successful query history; statement ID: 757f01f1-4e82-44db-9d30-446affec23ab
CREATE OR REPLACE TABLE workspace.silver.MedicationMaster
USING DELTA
AS
WITH CombinedMedications AS
(
    SELECT
        CodingSystem,
        MedicationCode,
        MedicationName,
        'Medication' AS Source,
        1 AS SourcePriority
    FROM workspace.silver.Medication

    UNION ALL

    SELECT
        CodingSystem,
        MedicationCode,
        MedicationName,
        'MedicationRequest' AS Source,
        2 AS SourcePriority
    FROM workspace.silver.MedicationRequest
),
RankedMedications AS
(
    SELECT
        *,
        ROW_NUMBER() OVER
        (
            PARTITION BY CodingSystem, MedicationCode
            ORDER BY
                CASE WHEN MedicationName IS NULL THEN 1 ELSE 0 END,
                SourcePriority,
                MedicationName
        ) AS RN
    FROM CombinedMedications
    WHERE MedicationCode IS NOT NULL
      AND CodingSystem IS NOT NULL
)
SELECT
    CodingSystem,
    MedicationCode,
    MedicationName,
    Source AS PreferredSource
FROM RankedMedications
WHERE RN = 1;
