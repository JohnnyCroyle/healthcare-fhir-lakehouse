-- Recovered successful query history; statement ID: 5849d190-7173-4dec-9181-e156a783e841
CREATE OR REPLACE TABLE workspace.silver.Condition
USING DELTA
AS
WITH Conditions AS
(
    SELECT e.resource AS r
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Condition'
)
SELECT
    r.id AS ConditionID,

    REGEXP_REPLACE(
        r.subject.reference, '^urn:uuid:', ''
    ) AS PatientID,

    REGEXP_REPLACE(
        r.encounter.reference, '^urn:uuid:', ''
    ) AS EncounterID,

    GET_JSON_OBJECT(r.code, '$.coding[0].code')
        AS ConditionCode,

    GET_JSON_OBJECT(r.code, '$.coding[0].system')
        AS CodingSystem,

    COALESCE(
        GET_JSON_OBJECT(r.code, '$.text'),
        GET_JSON_OBJECT(r.code, '$.coding[0].display')
    ) AS ConditionName,

    GET_JSON_OBJECT(
        TRY_ELEMENT_AT(r.category, 1),
        '$.coding[0].code'
    ) AS CategoryCode,

    GET_JSON_OBJECT(
        TRY_ELEMENT_AT(r.category, 1),
        '$.coding[0].display'
    ) AS CategoryName,

    TRY_ELEMENT_AT(r.clinicalStatus.coding, 1).code
        AS ClinicalStatus,

    TRY_ELEMENT_AT(r.verificationStatus.coding, 1).code
        AS VerificationStatus,

    TRY_CAST(r.onsetDateTime AS TIMESTAMP)
        AS OnsetDateTime,

    TRY_CAST(r.recordedDate AS TIMESTAMP)
        AS RecordedDateTime,

    TRY_CAST(r.abatementDateTime AS TIMESTAMP)
        AS AbatementDateTime,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(r), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted        

FROM Conditions;
