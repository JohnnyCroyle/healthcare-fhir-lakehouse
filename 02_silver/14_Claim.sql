-- ============================================================
-- Silver Layer: Claim
-- Grain: One record per ClaimID
-- Source: FHIR R4 Claim Resource
-- ============================================================

CREATE OR REPLACE TABLE workspace.silver.Claim
USING DELTA
AS
WITH Claims AS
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
    WHERE e.resource.resourceType = 'Claim'
)
SELECT
    r.id AS ClaimID,

    REGEXP_REPLACE(
        GET_JSON_OBJECT(RawJson, '$.patient.reference'),
        '^urn:uuid:', ''
    ) AS PatientID,

    NULLIF(
        SUBSTRING_INDEX(
            GET_JSON_OBJECT(RawJson, '$.provider.reference'),
            '|', -1
        ), ''
    ) AS OrganizationID,

    GET_JSON_OBJECT(
        RawJson, '$.provider.display'
    ) AS OrganizationName,

    NULLIF(
        SUBSTRING_INDEX(
            GET_JSON_OBJECT(RawJson, '$.facility.reference'),
            '|', -1
        ), ''
    ) AS LocationID,

    GET_JSON_OBJECT(
        RawJson, '$.facility.display'
    ) AS LocationName,

    GET_JSON_OBJECT(
        r.type, '$.coding[0].code'
    ) AS ClaimType,

    r.status AS Status,
    r.use AS ClaimUse,

    GET_JSON_OBJECT(
        RawJson, '$.priority.coding[0].code'
    ) AS PriorityCode,

    TRY_CAST(
        GET_JSON_OBJECT(RawJson, '$.created')
        AS TIMESTAMP
    ) AS CreatedDateTime,

    TRY_CAST(
        GET_JSON_OBJECT(RawJson, '$.billablePeriod.start')
        AS TIMESTAMP
    ) AS BillableStartDateTime,

    TRY_CAST(
        GET_JSON_OBJECT(RawJson, '$.billablePeriod.end')
        AS TIMESTAMP
    ) AS BillableEndDateTime,

    GET_JSON_OBJECT(
        RawJson, '$.insurance[0].coverage.display'
    ) AS InsuranceName,

    TRY_CAST(
        GET_JSON_OBJECT(RawJson, '$.insurance[0].focal')
        AS BOOLEAN
    ) AS IsFocalInsurance,

    TRY_CAST(
        GET_JSON_OBJECT(r.total, '$.value')
        AS DECIMAL(18,2)
    ) AS TotalAmount,

    GET_JSON_OBJECT(
        r.total, '$.currency'
    ) AS Currency,

    REGEXP_REPLACE(
        GET_JSON_OBJECT(RawJson, '$.prescription.reference'),
        '^urn:uuid:', ''
    ) AS MedicationRequestID,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(r), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted      

FROM Claims;