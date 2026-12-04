-- Recovered successful query history; statement ID: cecdfa91-cdc5-4d24-931f-21c66f8338a6
CREATE OR REPLACE TABLE workspace.silver.Procedure
USING DELTA
AS
WITH Procedures AS
(
    SELECT e.resource AS r
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Procedure'
)
SELECT
    r.id AS ProcedureID,

    REGEXP_REPLACE(
        r.subject.reference, '^urn:uuid:', ''
    ) AS PatientID,

    REGEXP_REPLACE(
        r.encounter.reference, '^urn:uuid:', ''
    ) AS EncounterID,

    NULLIF(
        SUBSTRING_INDEX(
            GET_JSON_OBJECT(r.location, '$.reference'),
            '|', -1
        ), ''
    ) AS LocationID,

    GET_JSON_OBJECT(r.location, '$.display')
        AS LocationName,

    GET_JSON_OBJECT(r.code, '$.coding[0].code')
        AS ProcedureCode,

    GET_JSON_OBJECT(r.code, '$.coding[0].system')
        AS CodingSystem,

    COALESCE(
        GET_JSON_OBJECT(r.code, '$.text'),
        GET_JSON_OBJECT(r.code, '$.coding[0].display')
    ) AS ProcedureName,

    r.status AS Status,

    TRY_CAST(r.performedPeriod.start AS TIMESTAMP)
        AS StartDateTime,

    TRY_CAST(r.performedPeriod.end AS TIMESTAMP)
        AS EndDateTime,

    TIMESTAMPDIFF(
        MINUTE,
        TRY_CAST(r.performedPeriod.start AS TIMESTAMP),
        TRY_CAST(r.performedPeriod.end AS TIMESTAMP)
    ) AS DurationMinutes,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(r), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted    

FROM Procedures;
