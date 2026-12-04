-- Recovered successful query history; statement ID: 11cf9835-e887-4c73-ada8-e3d261b2b850

CREATE OR REPLACE TABLE workspace.silver.ExplanationOfBenefit
USING DELTA
AS
WITH EOB AS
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

    REGEXP_REPLACE(
        GET_JSON_OBJECT(RawJson, '$.claim.reference'),
        '^urn:uuid:', ''
    ) AS ClaimID,

    REGEXP_REPLACE(
        GET_JSON_OBJECT(RawJson, '$.patient.reference'),
        '^urn:uuid:', ''
    ) AS PatientID,

    NULLIF(SUBSTRING_INDEX(
        GET_JSON_OBJECT(RawJson, '$.provider.reference'),
        '|', -1
    ), '') AS ProviderNPI,

    NULLIF(SUBSTRING_INDEX(
        GET_JSON_OBJECT(RawJson, '$.facility.reference'),
        '|', -1
    ), '') AS LocationID,

    GET_JSON_OBJECT(
        RawJson, '$.facility.display'
    ) AS LocationName,

    GET_JSON_OBJECT(
        r.type, '$.coding[0].code'
    ) AS ClaimType,

    r.status AS Status,
    r.use AS ClaimUse,
    r.outcome AS Outcome,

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
        RawJson, '$.insurer.display'
    ) AS InsurerName,

    GET_JSON_OBJECT(
        RawJson, '$.insurance[0].coverage.display'
    ) AS InsuranceName,

    TRY_CAST(
        GET_JSON_OBJECT(RawJson, '$.insurance[0].focal')
        AS BOOLEAN
    ) AS IsFocalInsurance,

    NULLIF(SUBSTRING_INDEX(
        GET_JSON_OBJECT(
            RawJson, '$.careTeam[0].provider.reference'
        ), '|', -1
    ), '') AS CareTeamProviderNPI,

    GET_JSON_OBJECT(
        RawJson, '$.careTeam[0].role.coding[0].code'
    ) AS CareTeamRole,

    GET_JSON_OBJECT(
        r.total, '$[0].category.coding[0].code'
    ) AS TotalCategory,

    TRY_CAST(
        GET_JSON_OBJECT(r.total, '$[0].amount.value')
        AS DECIMAL(18,2)
    ) AS SubmittedAmount,

    GET_JSON_OBJECT(
        r.total, '$[0].amount.currency'
    ) AS SubmittedCurrency,

    TRY_CAST(
        GET_JSON_OBJECT(RawJson, '$.payment.amount.value')
        AS DECIMAL(18,2)
    ) AS PaymentAmount,

    GET_JSON_OBJECT(
        RawJson, '$.payment.amount.currency'
    ) AS PaymentCurrency,

    TRY_CAST(
        GET_JSON_OBJECT(RawJson, '$.payment.date')
        AS DATE
    ) AS PaymentDate,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(RawJson, 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted

FROM EOB;