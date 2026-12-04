-- Recovered successful query history; statement ID: 10d3fad2-d90b-4b7c-bfb3-4dec227cc4a7
CREATE OR REPLACE TABLE workspace.silver.ObservationComponent
USING DELTA
AS
WITH Observations AS
(
    SELECT e.resource AS r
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

    pos + 1 AS ComponentSequence,

    TRY_ELEMENT_AT(c.code.coding, 1).code
        AS ComponentCode,

    TRY_ELEMENT_AT(c.code.coding, 1).system
        AS CodingSystem,

    COALESCE(
        c.code.text,
        TRY_ELEMENT_AT(c.code.coding, 1).display
    ) AS ComponentName,

    TRY_CAST(c.valueQuantity.value AS DOUBLE)
        AS NumericValue,

    c.valueQuantity.unit AS Unit,
    c.valueQuantity.code AS UnitCode,
    c.valueQuantity.system AS UnitSystem,

    GET_JSON_OBJECT(TO_JSON(c), '$.valueString')
        AS TextValue,

    GET_JSON_OBJECT(
        TO_JSON(c), '$.valueCodeableConcept.coding[0].code'
    ) AS CodedValue,

    GET_JSON_OBJECT(
        TO_JSON(c), '$.valueCodeableConcept.coding[0].system'
    ) AS CodedValueSystem,

    GET_JSON_OBJECT(
        TO_JSON(c), '$.valueCodeableConcept.coding[0].display'
    ) AS CodedValueDescription,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(c), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted    

FROM Observations
LATERAL VIEW POSEXPLODE(r.component) AS pos, c;
