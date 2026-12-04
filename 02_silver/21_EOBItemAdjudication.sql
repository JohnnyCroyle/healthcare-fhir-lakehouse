CREATE OR REPLACE TABLE workspace.silver.EOBItemAdjudication
USING DELTA
AS
SELECT
    EOBID,
    ItemSequence,
    pos + 1 AS AdjudicationSequence,

    GET_JSON_OBJECT(x, '$.category.coding[0].code') AS AdjudicationCode,
    GET_JSON_OBJECT(x, '$.category.coding[0].system') AS CodingSystem,
    GET_JSON_OBJECT(x, '$.category.coding[0].display') AS AdjudicationName,

    TRY_CAST(GET_JSON_OBJECT(x, '$.amount.value') AS DECIMAL(18,6)) AS Amount,
    GET_JSON_OBJECT(x, '$.amount.currency') AS Currency,
    TRY_CAST(GET_JSON_OBJECT(x, '$.value') AS DECIMAL(18,6)) AS AdjudicationValue,

    x AS RawAdjudicationJson,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(x, 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted

FROM workspace.silver.EOBItem
LATERAL VIEW POSEXPLODE(
    FROM_JSON(
        GET_JSON_OBJECT(RawItemJson, '$.adjudication'),
        'ARRAY<STRING>'
    )
) AS pos, x;