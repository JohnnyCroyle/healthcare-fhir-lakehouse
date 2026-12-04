-- Recovered successful query history; statement ID: 709293e2-ac2d-4571-9816-d82fe47db87a
CREATE OR REPLACE TABLE workspace.silver.ClaimDiagnosis
USING DELTA
AS
WITH Claims AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Claim'
),
ClaimDiagnoses AS
(
    SELECT
        GET_JSON_OBJECT(RawJson, '$.id') AS ClaimID,
        DiagnosisJson
    FROM Claims
    LATERAL VIEW EXPLODE(
        FROM_JSON(
            GET_JSON_OBJECT(RawJson, '$.diagnosis'),
            'ARRAY<STRING>'
        )
    ) AS DiagnosisJson
)
SELECT
    ClaimID,

    TRY_CAST(
        GET_JSON_OBJECT(DiagnosisJson, '$.sequence')
        AS INT
    ) AS DiagnosisSequence,

    REGEXP_REPLACE(
        GET_JSON_OBJECT(
            DiagnosisJson,
            '$.diagnosisReference.reference'
        ),
        '^urn:uuid:', ''
    ) AS ConditionID,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(DiagnosisJson, 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted


FROM ClaimDiagnoses;
