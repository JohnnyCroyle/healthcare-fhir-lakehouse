-- Recovered successful query history; statement ID: e41bb137-e7b0-4527-9dbd-d47de7247868
CREATE OR REPLACE TABLE workspace.silver.Observation
USING DELTA
AS
WITH Observations AS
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
    WHERE e.resource.resourceType = 'Observation'
)
SELECT
    r.id AS ObservationID,

    REGEXP_REPLACE(
        r.subject.reference, '^urn:uuid:', ''
    ) AS PatientID,

    REGEXP_REPLACE(
        r.encounter.reference, '^urn:uuid:', ''
    ) AS EncounterID,

    GET_JSON_OBJECT(r.code, '$.coding[0].code')
        AS ObservationCode,

    GET_JSON_OBJECT(r.code, '$.coding[0].system')
        AS CodingSystem,

    COALESCE(
        GET_JSON_OBJECT(r.code, '$.text'),
        GET_JSON_OBJECT(r.code, '$.coding[0].display')
    ) AS ObservationName,

    GET_JSON_OBJECT(
        TRY_ELEMENT_AT(r.category, 1),
        '$.coding[0].code'
    ) AS CategoryCode,

    GET_JSON_OBJECT(
        TRY_ELEMENT_AT(r.category, 1),
        '$.coding[0].display'
    ) AS CategoryName,

    r.status AS Status,

    TRY_CAST(r.effectiveDateTime AS TIMESTAMP)
        AS EffectiveDateTime,

    TRY_CAST(r.issued AS TIMESTAMP)
        AS IssuedDateTime,

    TRY_CAST(
        GET_JSON_OBJECT(RawJson, '$.valueQuantity.value')
        AS DOUBLE
    ) AS NumericValue,

    GET_JSON_OBJECT(RawJson, '$.valueQuantity.unit')
        AS Unit,

    GET_JSON_OBJECT(RawJson, '$.valueQuantity.code')
        AS UnitCode,

    GET_JSON_OBJECT(RawJson, '$.valueQuantity.system')
        AS UnitSystem,

    GET_JSON_OBJECT(RawJson, '$.valueString')
        AS TextValue,

    GET_JSON_OBJECT(
        RawJson, '$.valueCodeableConcept.coding[0].code'
    ) AS CodedValue,

    GET_JSON_OBJECT(
        RawJson, '$.valueCodeableConcept.coding[0].system'
    ) AS CodedValueSystem,

    COALESCE(
        GET_JSON_OBJECT(RawJson, '$.valueCodeableConcept.text'),
        GET_JSON_OBJECT(
            RawJson, '$.valueCodeableConcept.coding[0].display'
        )
    ) AS CodedValueDescription,

    CASE
        WHEN GET_JSON_OBJECT(RawJson, '$.valueQuantity')
            IS NOT NULL THEN 'Numeric'
        WHEN GET_JSON_OBJECT(RawJson, '$.valueString')
            IS NOT NULL THEN 'String'
        WHEN GET_JSON_OBJECT(RawJson, '$.valueCodeableConcept')
            IS NOT NULL THEN 'Coded'
        WHEN GET_JSON_OBJECT(RawJson, '$.component')
            IS NOT NULL THEN 'Component'
        ELSE 'Unknown'
    END AS ResultType,

    GET_JSON_OBJECT(RawJson, '$.component') IS NOT NULL
        AS HasComponents,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(r), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted        

FROM Observations;
