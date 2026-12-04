-- Recovered successful query history; statement ID: d2b16ce2-443b-410a-a051-301456f6cb41
CREATE OR REPLACE TABLE workspace.silver.Medication
USING DELTA
AS
WITH Medications AS
(
    SELECT e.resource AS r
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Medication'
)
SELECT
    r.id AS MedicationID,

    GET_JSON_OBJECT(r.code, '$.coding[0].code')
        AS MedicationCode,

    GET_JSON_OBJECT(r.code, '$.coding[0].system')
        AS CodingSystem,

    COALESCE(
        GET_JSON_OBJECT(r.code, '$.text'),
        GET_JSON_OBJECT(r.code, '$.coding[0].display')
    ) AS MedicationName,

    r.status AS Status,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(r), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted      

FROM Medications;
