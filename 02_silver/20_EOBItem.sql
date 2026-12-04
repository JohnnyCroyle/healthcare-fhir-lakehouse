CREATE OR REPLACE TABLE workspace.silver.EOBItem
USING DELTA
AS
WITH src AS
(
    SELECT
        e.resource AS r,
        TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'ExplanationOfBenefit'
)
SELECT
    r.id AS EOBID,
    TRY_CAST(GET_JSON_OBJECT(x, '$.sequence') AS INT) AS ItemSequence,
    REGEXP_REPLACE(GET_JSON_OBJECT(x, '$.encounter[0].reference'), '^urn:uuid:', '') AS EncounterID,
    GET_JSON_OBJECT(x, '$.productOrService.coding[0].code') AS ServiceCode,
    GET_JSON_OBJECT(x, '$.productOrService.coding[0].system') AS CodingSystem,
    COALESCE(
        GET_JSON_OBJECT(x, '$.productOrService.text'),
        GET_JSON_OBJECT(x, '$.productOrService.coding[0].display')
    ) AS ServiceDescription,
    GET_JSON_OBJECT(x, '$.category.coding[0].code') AS CategoryCode,
    GET_JSON_OBJECT(x, '$.category.coding[0].display') AS CategoryName,
    GET_JSON_OBJECT(x, '$.locationCodeableConcept.coding[0].code') AS PlaceOfServiceCode,
    GET_JSON_OBJECT(x, '$.locationCodeableConcept.coding[0].display') AS PlaceOfServiceName,
    TRY_CAST(GET_JSON_OBJECT(x, '$.servicedPeriod.start') AS TIMESTAMP) AS ServiceStartDateTime,
    TRY_CAST(GET_JSON_OBJECT(x, '$.servicedPeriod.end') AS TIMESTAMP) AS ServiceEndDateTime,
    TRY_CAST(GET_JSON_OBJECT(x, '$.net.value') AS DECIMAL(18,2)) AS NetAmount,
    GET_JSON_OBJECT(x, '$.net.currency') AS Currency,
    JSON_ARRAY_LENGTH(GET_JSON_OBJECT(x, '$.adjudication')) AS AdjudicationCount,
    x AS RawItemJson,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(x, 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted

FROM src
LATERAL VIEW EXPLODE(
    FROM_JSON(
        GET_JSON_OBJECT(RawJson, '$.item'),
        'ARRAY<STRING>'
    )
) AS x;