-- Recovered successful query history; statement ID: 0dd60c70-a335-4905-be73-197e2e1b5b49
CREATE OR REPLACE TABLE workspace.silver.MedicationRequest
USING DELTA
AS
WITH MedicationRequests AS
(
    SELECT e.resource AS r
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'MedicationRequest'
),
MedicationDetails AS
(
    SELECT
        r,
        TRY_ELEMENT_AT(r.dosageInstruction, 1) AS Dosage,
        TRY_ELEMENT_AT(r.reasonReference, 1) AS Reason,

        TRY_ELEMENT_AT(
            r.medicationCodeableConcept.coding, 1
        ) AS MedicationCoding,

        REGEXP_REPLACE(
            r.medicationReference.reference,
            '^urn:uuid:', ''
        ) AS MedicationID

    FROM MedicationRequests
)
SELECT
    r.id AS MedicationRequestID,

    REGEXP_REPLACE(
        r.subject.reference, '^urn:uuid:', ''
    ) AS PatientID,

    REGEXP_REPLACE(
        r.encounter.reference, '^urn:uuid:', ''
    ) AS EncounterID,

    NULLIF(
        SUBSTRING_INDEX(r.requester.reference, '|', -1),
        ''
    ) AS ProviderNPI,

    r.requester.display AS ProviderName,

    REGEXP_REPLACE(
        Reason.reference, '^urn:uuid:', ''
    ) AS ReasonReferenceID,

    Reason.display AS ReasonDescription,

    d.MedicationID,

    COALESCE(
        MedicationCoding.code,
        m.MedicationCode
    ) AS MedicationCode,

    COALESCE(
        MedicationCoding.system,
        m.CodingSystem
    ) AS CodingSystem,

    COALESCE(
        r.medicationCodeableConcept.text,
        MedicationCoding.display,
        m.MedicationName
    ) AS MedicationName,

    CASE
        WHEN MedicationCoding.code IS NOT NULL
            THEN 'Embedded'
        WHEN m.MedicationID IS NOT NULL
            THEN 'Reference'
        ELSE 'Unresolved'
    END AS MedicationSource,

    r.status AS Status,
    r.intent AS Intent,

    GET_JSON_OBJECT(
        TRY_ELEMENT_AT(r.category, 1),
        '$.coding[0].code'
    ) AS CategoryCode,

    GET_JSON_OBJECT(
        TRY_ELEMENT_AT(r.category, 1),
        '$.coding[0].display'
    ) AS CategoryName,

    TRY_CAST(r.authoredOn AS TIMESTAMP)
        AS AuthoredDateTime,

    Dosage.sequence AS DosageSequence,
    Dosage.asNeededBoolean AS AsNeeded,

    TRY_ELEMENT_AT(
        Dosage.doseAndRate, 1
    ).doseQuantity.value AS DoseQuantity,

    Dosage.timing.repeat.frequency AS Frequency,
    Dosage.timing.repeat.period AS Period,
    Dosage.timing.repeat.periodUnit AS PeriodUnit,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(r), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted      

FROM MedicationDetails d
LEFT JOIN workspace.silver.Medication m
    ON d.MedicationID = m.MedicationID;
