-- Recovered successful query history; statement ID: 5a169950-738d-4c13-a9d7-a5f18d72acaf
CREATE OR REPLACE TABLE workspace.silver.ClaimSupportingInfo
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
SupportingInfo AS
(
    SELECT
        GET_JSON_OBJECT(RawJson, '$.id') AS ClaimID,
        InfoJson
    FROM Claims
    LATERAL VIEW EXPLODE(
        FROM_JSON(
            GET_JSON_OBJECT(RawJson, '$.supportingInfo'),
            'ARRAY<STRING>'
        )
    ) AS InfoJson
)
SELECT
    ClaimID,

    TRY_CAST(
        GET_JSON_OBJECT(InfoJson, '$.sequence')
        AS INT
    ) AS InformationSequence,

    GET_JSON_OBJECT(
        InfoJson, '$.category.coding[0].code'
    ) AS CategoryCode,

    GET_JSON_OBJECT(
        InfoJson, '$.category.coding[0].system'
    ) AS CategoryCodingSystem,

    GET_JSON_OBJECT(
        InfoJson, '$.category.coding[0].display'
    ) AS CategoryDescription,

    InfoJson AS RawSupportingInfo

FROM SupportingInfo;
