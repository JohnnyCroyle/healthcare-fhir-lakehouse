-- Recovered successful query history; statement ID: 8afc4f75-e84d-4b70-95cf-95e16788e2eb
CREATE OR REPLACE TABLE workspace.silver.Encounter
USING DELTA
AS
WITH Encounters AS
(
    SELECT e.resource AS r
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Encounter'
)
SELECT
    r.id AS EncounterID,

    REPLACE(r.subject.reference, 'urn:uuid:', '') 
        AS PatientID,

    r.status AS EncounterStatus,
    r.class.code AS EncounterClass,

    GET_JSON_OBJECT(r.type, '$[0].coding[0].code')
        AS EncounterTypeCode,

    GET_JSON_OBJECT(r.type, '$[0].text')
        AS EncounterType,

    TRY_CAST(r.period.start AS TIMESTAMP)
        AS StartDateTime,

    TRY_CAST(r.period.end AS TIMESTAMP)
        AS EndDateTime,

    TIMESTAMPDIFF(
        MINUTE,
        TRY_CAST(r.period.start AS TIMESTAMP),
        TRY_CAST(r.period.end AS TIMESTAMP)
    ) AS DurationMinutes,

    TRY_ELEMENT_AT(r.participant, 1).individual.display
        AS ProviderName,

    SPLIT_PART(
        TRY_ELEMENT_AT(r.participant, 1).individual.reference,
        '|', 2
    ) AS ProviderNPI,

    SPLIT_PART(r.serviceProvider.reference, '|', 2)
        AS OrganizationID,

    r.serviceProvider.display AS OrganizationName,

    SPLIT_PART(
        GET_JSON_OBJECT(r.location, '$[0].location.reference'),
        '|', 2
    ) AS LocationID,

    GET_JSON_OBJECT(r.location, '$[0].location.display')
        AS LocationName,

    TRY_ELEMENT_AT(
        TRY_ELEMENT_AT(r.reasonCode, 1).coding, 1
    ).code AS ReasonCode,

    TRY_ELEMENT_AT(
        TRY_ELEMENT_AT(r.reasonCode, 1).coding, 1
    ).display AS ReasonForVisit,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(r), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted


FROM Encounters;
