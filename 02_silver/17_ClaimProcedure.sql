-- Recovered successful query history; statement ID: 3afa7585-338a-4b80-9dbd-28ff46ddca5b
CREATE OR REPLACE TABLE workspace.silver.ClaimProcedure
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
ClaimProcedures AS
(
    SELECT
        GET_JSON_OBJECT(RawJson, '$.id') AS ClaimID,
        ProcedureJson
    FROM Claims
    LATERAL VIEW EXPLODE(
        FROM_JSON(
            GET_JSON_OBJECT(RawJson, '$.procedure'),
            'ARRAY<STRING>'
        )
    ) AS ProcedureJson
)
SELECT
    ClaimID,

    TRY_CAST(
        GET_JSON_OBJECT(ProcedureJson, '$.sequence')
        AS INT
    ) AS ProcedureSequence,

    REGEXP_REPLACE(
        GET_JSON_OBJECT(
            ProcedureJson,
            '$.procedureReference.reference'
        ),
        '^urn:uuid:', ''
    ) AS ProcedureID,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(procedurejson, 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted       

FROM ClaimProcedures;
