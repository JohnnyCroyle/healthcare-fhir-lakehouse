-- Recovered successful query history; statement ID: 74e23a91-3ef4-47de-8c1e-c98de23cb9cd
CREATE OR REPLACE TABLE workspace.silver.MedicationAdministration
USING DELTA
AS
WITH Administrations AS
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
    WHERE e.resource.resourceType = 'MedicationAdministration'
),
AdministrationDetails AS
(
    SELECT
        r,
        RawJson,
        TRY_ELEMENT_AT(
            r.medicationCodeableConcept.coding, 1
        ) AS MedicationCoding,
        TRY_ELEMENT_AT(
            r.reasonReference, 1
        ) AS Reason
    FROM Administrations
)
SELECT
    r.id AS MedicationAdministrationID,

    REGEXP_REPLACE(
        r.subject.reference, '^urn:uuid:', ''
    ) AS PatientID,

    REGEXP_REPLACE(
        r.context.reference, '^urn:uuid:', ''
    ) AS EncounterID,

    MedicationCoding.code AS MedicationCode,
    MedicationCoding.system AS CodingSystem,

    COALESCE(
        r.medicationCodeableConcept.text,
        MedicationCoding.display
    ) AS MedicationName,

    REGEXP_REPLACE(
        Reason.reference, '^urn:uuid:', ''
    ) AS ReasonReferenceID,

    Reason.display AS ReasonDescription,

    TRY_CAST(r.effectiveDateTime AS TIMESTAMP)
        AS AdministrationDateTime,

    r.status AS Status,

    TRY_CAST(
        GET_JSON_OBJECT(RawJson, '$.dosage.dose.value')
        AS DOUBLE
    ) AS DoseQuantity,

    GET_JSON_OBJECT(
        RawJson, '$.dosage.dose.unit'
    ) AS DoseUnit,

    GET_JSON_OBJECT(
        RawJson, '$.dosage.dose.code'
    ) AS DoseUnitCode,

    GET_JSON_OBJECT(
        RawJson, '$.dosage.dose.system'
    ) AS DoseUnitSystem,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(r), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted    

FROM AdministrationDetails;
