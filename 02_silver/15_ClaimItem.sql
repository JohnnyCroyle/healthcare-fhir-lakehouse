-- Recovered successful query history; statement ID: a3051a99-b3c5-4fe8-ad8b-6cddf3ad4f61
CREATE OR REPLACE TABLE workspace.silver.ClaimItem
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
ClaimItems AS
(
    SELECT
        GET_JSON_OBJECT(RawJson, '$.id') AS ClaimID,
        ItemJson
    FROM Claims
    LATERAL VIEW EXPLODE(
        FROM_JSON(
            GET_JSON_OBJECT(RawJson, '$.item'),
            'ARRAY<STRING>'
        )
    ) AS ItemJson
)
SELECT
    ClaimID,

    TRY_CAST(
        GET_JSON_OBJECT(ItemJson, '$.sequence')
        AS INT
    ) AS ItemSequence,

    REGEXP_REPLACE(
        GET_JSON_OBJECT(ItemJson, '$.encounter[0].reference'),
        '^urn:uuid:', ''
    ) AS EncounterID,

    TRY_CAST(
        GET_JSON_OBJECT(ItemJson, '$.diagnosisSequence[0]')
        AS INT
    ) AS DiagnosisSequence,

    TRY_CAST(
        GET_JSON_OBJECT(ItemJson, '$.procedureSequence[0]')
        AS INT
    ) AS ProcedureSequence,

    TRY_CAST(
        GET_JSON_OBJECT(ItemJson, '$.informationSequence[0]')
        AS INT
    ) AS InformationSequence,

    GET_JSON_OBJECT(
        ItemJson, '$.productOrService.coding[0].code'
    ) AS ServiceCode,

    GET_JSON_OBJECT(
        ItemJson, '$.productOrService.coding[0].system'
    ) AS CodingSystem,

    COALESCE(
        GET_JSON_OBJECT(ItemJson, '$.productOrService.text'),
        GET_JSON_OBJECT(ItemJson, '$.productOrService.coding[0].display')
    ) AS ServiceDescription,

    TRY_CAST(
        GET_JSON_OBJECT(ItemJson, '$.net.value')
        AS DECIMAL(18,2)
    ) AS NetAmount,

    GET_JSON_OBJECT(
        ItemJson, '$.net.currency'
    ) AS Currency,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(ItemJson, 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted


FROM ClaimItems;
