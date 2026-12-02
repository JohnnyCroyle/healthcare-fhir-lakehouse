-- Historical discovery and validation; some queries reflect intermediate schemas.
-- 5ee52d00-2894-4670-bc7f-2ad19ce48406
SELECT
    CURRENT_DATE() AS Today,
    CURRENT_CATALOG() AS CatalogName,
    CURRENT_SCHEMA() AS SchemaName;

-- cc95e6c4-1e49-40ef-a0cc-c7b1099091ac
SELECT
    CURRENT_DATE() AS Today,
    CURRENT_CATALOG() AS CatalogName,
    CURRENT_SCHEMA() AS SchemaName;

-- b6a9ea03-3c6a-4b2e-8d92-37bd807723fd
SELECT
    CURRENT_DATE() AS Today,
    CURRENT_CATALOG() AS CatalogName,
    CURRENT_SCHEMA() AS SchemaName;

-- d4b329aa-37cc-4b55-a3be-d97fa4c06fe9
SELECT
    CURRENT_DATE() AS Today,
    CURRENT_CATALOG() AS CatalogName,
    CURRENT_SCHEMA() AS SchemaName;

-- db339276-2255-45de-ad74-02de73228be8
SELECT *
FROM read_files(
    '/Volumes/shaip_electronic_health_records_ehr_data_cardiology/electronic_health_records/cardiology/',
    format => 'text',
    wholeText => true
)
LIMIT 5;

-- bfb26b00-ea8e-4136-93d4-9ede1cdced4f
SELECT *
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/',
    format => 'json',
    multiLine => true
)
LIMIT 5;

-- 9bc2b5dc-a42d-4a59-9cad-7998db9afbed
SELECT *
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/',
    format => 'json',
    multiLine => true
)
LIMIT 5;

-- 50c773ec-7229-457f-9b2b-d98d48dd1ce4
self._target(*self._args, **self._kwargs);

-- 0dd549fc-70e6-404e-bc79-655292c2c7b1
SELECT

    resourceType,
    type,
    SIZE(entry) AS EntryCount
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/',
    format => 'json',
    multiLine => true
)
LIMIT 10;

-- cd4b302b-c9a1-4907-bade-76e3ddefd635
SELECT

    resourceType,
    type,
    SIZE(entry) AS EntryCount
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/',
    format => 'json',
    multiLine => true
)
LIMIT 10;

-- dac79094-c47e-4414-a379-9456baa0ebdb
SELECT

    resourceType,
    type,
    SIZE(entry) AS EntryCount
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/',
    format => 'json',
    multiLine => true
)
LIMIT 10;

-- 2c15189c-7493-49f3-bbd1-d1d097b6b393
SELECT
    e.resource.resourceType AS ResourceType,
    COUNT(*) AS RecordCount
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
GROUP BY e.resource.resourceType
ORDER BY RecordCount DESC;

-- a05f71fb-35ee-4baa-8a82-1c1c3367beaa
SELECT
    e.resource.id AS PatientID,
    GET_JSON_OBJECT(e.resource.name, '$[0].given[0]') AS FirstName,
    GET_JSON_OBJECT(e.resource.name, '$[0].family') AS LastName,
    e.resource.birthDate AS DateOfBirth,
    e.resource.gender AS Gender
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Patient'
LIMIT 20;

-- 2f6423be-5af5-4ce1-89f7-36f534742416
SELECT
    TO_JSON(e.resource) AS PatientDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Patient'
LIMIT 1;

-- 717ea072-d419-4ee2-8da6-4c1597535335
SELECT
    e.resource.*
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Patient'
AND e.resource.id = '5023649c-df68-3e03-8b3a-a6836cc42c39';

-- 5cbac52d-1e04-40bf-82d4-9b803ecd52e0
SELECT *
FROM workspace.silver.Patient;

-- 543a2de9-3815-457d-af82-33afadb812bf
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT PatientID) AS UniquePatients
FROM workspace.silver.Patient;

-- fbcbc2ae-a11b-43e8-b1f9-d728bba0fb4a
SELECT
    TO_JSON(e.resource) AS EncounterDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Encounter'
LIMIT 1;

-- 3d0586fb-7e62-47b0-8dbe-b569eae34056
SELECT *
FROM workspace.silver.Encounter
LIMIT 20;

-- e7a5db97-8f16-43b9-b6b4-690c5945d044
SELECT
    p.MRN,
    p.FirstName,
    p.LastName,
    p.DateOfBirth,
    e.EncounterID,
    e.EncounterClass,
    e.EncounterType,
    e.StartDateTime,
    e.EndDateTime,
    e.DurationMinutes,
    e.ProviderName,
    e.OrganizationName,
    e.ReasonForVisit
FROM workspace.silver.Patient p
INNER JOIN workspace.silver.Encounter e
    ON p.PatientID = e.PatientID
ORDER BY p.PatientID, e.StartDateTime;

-- f868b3ed-f219-45f5-a9d6-c4e494d6b772
SELECT
    'Patient' AS TableName,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT PatientID) AS UniqueIDs
FROM workspace.silver.Patient

UNION ALL

SELECT
    'Encounter',
    COUNT(*),
    COUNT(DISTINCT EncounterID)
FROM workspace.silver.Encounter;

-- 68c34f9c-47c1-4b4c-8fcf-d18149f1dd5e
SELECT
    TO_JSON(e.resource) AS ProviderDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Practitioner'
LIMIT 1;

-- 09d37d09-14ed-429d-87ca-5888e8714d43
SELECT *
FROM workspace.silver.Provider;

-- 32c32e39-4daf-461c-bd6d-80b774e6edb0
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ProviderID) AS UniqueProviderIDs,
    COUNT(DISTINCT NPI) AS UniqueNPIs
FROM workspace.silver.Provider;

-- b47c88c5-654b-4e56-ad4f-acce72b12df7
SELECT e.*
FROM workspace.silver.Encounter e
LEFT ANTI JOIN workspace.silver.Provider p
    ON e.ProviderNPI = p.NPI;

-- 2e4b6858-9773-4411-8626-da45935806f9
SELECT
    TO_JSON(e.resource) AS OrganizationDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Organization'
LIMIT 1;

-- b0f4f198-48c2-48f8-bb1e-8c6fb99569dd
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT OrganizationID) AS UniqueIDs
FROM workspace.silver.Organization;

-- 07ca072b-ba71-49dc-89d8-0bca6beb3538
SELECT e.*
FROM workspace.silver.Encounter e
LEFT ANTI JOIN workspace.silver.Organization o
    ON e.OrganizationID = o.OrganizationID;

-- 7f8d0c58-6870-4f31-baad-bc4b2ef851b9
SELECT
    TO_JSON(e.resource) AS LocationDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Location'
LIMIT 1;

-- 85dec477-55e8-40bc-80af-b2428fd25a27
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT LocationID) AS UniqueIDs
FROM workspace.silver.Location;

-- 4a09d6da-ef49-454c-969c-21956d7eb2c8
SELECT l.*
FROM workspace.silver.Location l
LEFT ANTI JOIN workspace.silver.Organization o
    ON l.OrganizationID = o.OrganizationID;

-- 7362a0b2-6477-43ae-90aa-a774e2aa9bad
SELECT
    TO_JSON(e.resource) AS LocationDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Location'
  AND e.resource.id = 'bb1ad573-19b8-9cd8-68fb-0e6f684df992';

-- ba215351-45ad-4aeb-9020-c66ce44ecd65
SELECT *
FROM workspace.silver.Location
WHERE LocationID = 'bb1ad573-19b8-9cd8-68fb-0e6f684df992';

-- f99e3b5a-b2f9-42c0-adb0-b37c715244c7
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT LocationID) AS UniqueIDs
FROM workspace.silver.Location;

-- ef5ef5f2-e436-459a-b4df-5c15ae4eadf4
SELECT l.*
FROM workspace.silver.Location l
LEFT ANTI JOIN workspace.silver.Organization o
    ON l.OrganizationID = o.OrganizationID
WHERE l.OrganizationID IS NOT NULL;

-- 3f576c31-1a4d-4d5c-bdd9-be58e7970d2b
SELECT
    TO_JSON(e.resource) AS ConditionDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Condition'
LIMIT 1;

-- efac26b3-3aed-4ac4-bb3a-50f0e3373ecb
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ConditionID) AS UniqueIDs
FROM workspace.silver.Condition;

-- c8be11a5-e012-4ef9-8aec-a4e4ca4b1eed
SELECT c.*
FROM workspace.silver.Condition c
LEFT ANTI JOIN workspace.silver.Patient p
    ON c.PatientID = p.PatientID;

-- bb15ed9a-d88c-432e-ae2a-11eecf090be4
SELECT
    c.ConditionCode,
    c.ConditionName,
    c.CodingSystem,
    COUNT(DISTINCT c.PatientID) AS PatientCount,
    COUNT(*) AS ConditionCount
FROM workspace.silver.Condition c
GROUP BY
    c.ConditionCode,
    c.ConditionName,
    c.CodingSystem
ORDER BY PatientCount DESC
LIMIT 20;

-- 4e514e7b-5986-4ecb-821d-019f390772c8
SELECT
    TO_JSON(e.resource) AS ProcedureDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Procedure'
LIMIT 1;

-- 7cd13729-21f0-493d-a4a3-ffb635d66fa9
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ProcedureID) AS UniqueIDs
FROM workspace.silver.Procedure;

-- 5af3395f-14ac-44aa-bad2-9c28b4a54ba0
SELECT
    'Patient' AS Relationship,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.Procedure pr
LEFT ANTI JOIN workspace.silver.Patient p
    ON pr.PatientID = p.PatientID

UNION ALL

SELECT
    'Encounter',
    COUNT(*)
FROM workspace.silver.Procedure pr
LEFT ANTI JOIN workspace.silver.Encounter e
    ON pr.EncounterID = e.EncounterID
WHERE pr.EncounterID IS NOT NULL

UNION ALL

SELECT
    'Location',
    COUNT(*)
FROM workspace.silver.Procedure pr
LEFT ANTI JOIN workspace.silver.Location l
    ON pr.LocationID = l.LocationID
WHERE pr.LocationID IS NOT NULL;

-- 2d34503f-2a45-43cd-b26a-eea23fc8bf02
SELECT
  *
FROM workspace.silver.Procedure pr;

-- d3903d2a-95c3-4c79-a526-532a13e317bf
SELECT
    TO_JSON(e.resource) AS ObservationDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Observation'
LIMIT 1;

-- 0d61439a-74a6-4f75-a40b-963c6b33027f
WITH Observations AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Observation'
)
SELECT
    COUNT(*) AS TotalRecords,

    COUNT(GET_JSON_OBJECT(RawJson, '$.valueQuantity'))
        AS NumericResults,

    COUNT(GET_JSON_OBJECT(RawJson, '$.valueString'))
        AS StringResults,

    COUNT(GET_JSON_OBJECT(RawJson, '$.valueCodeableConcept'))
        AS CodedResults,

    COUNT(GET_JSON_OBJECT(RawJson, '$.valueBoolean'))
        AS BooleanResults,

    COUNT(GET_JSON_OBJECT(RawJson, '$.component'))
        AS ComponentResults

FROM Observations;

-- a752c8a7-a452-4b7b-b152-04293ee773b6
SELECT
    TO_JSON(e.resource) AS ObservationDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Observation'
  AND GET_JSON_OBJECT(
      TO_JSON(e.resource), '$.component'
  ) IS NOT NULL
LIMIT 1;

-- 42b1ee98-be78-40eb-96c1-0f653239e86e
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ObservationID) AS UniqueIDs
FROM workspace.silver.observation;

-- bff108cd-63e4-469c-b69f-84c713c0cc34
WITH Observations AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Observation'
)
SELECT
    COUNT(*) AS TotalRecords,

    COUNT(GET_JSON_OBJECT(RawJson, '$.valueQuantity'))
        AS NumericResults,

    COUNT(GET_JSON_OBJECT(RawJson, '$.valueString'))
        AS StringResults,

    COUNT(GET_JSON_OBJECT(RawJson, '$.valueCodeableConcept'))
        AS CodedResults,

    COUNT(GET_JSON_OBJECT(RawJson, '$.valueBoolean'))
        AS BooleanResults,

    COUNT(GET_JSON_OBJECT(RawJson, '$.component'))
        AS ComponentResults

FROM Observations;

-- be80b206-92b2-4805-9252-f712da32313c
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ObservationID) AS UniqueIDs
FROM workspace.silver.observationcomponent;

-- 0b1f4a7d-dc00-4a42-8289-4b9a626dff5d
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ObservationID, ComponentSequence)
        AS UniqueCompositeKeys
FROM workspace.silver.ObservationComponent;

-- 05224ae5-a884-4a56-ae5b-44900920fdf8
SELECT
    'Orphaned Components' AS Validation,
    COUNT(*) AS FailedRecords
FROM workspace.silver.ObservationComponent c
LEFT ANTI JOIN workspace.silver.Observation o
    ON c.ObservationID = o.ObservationID

UNION ALL

SELECT
    'Missing Components',
    COUNT(*)
FROM workspace.silver.Observation o
LEFT ANTI JOIN workspace.silver.ObservationComponent c
    ON o.ObservationID = c.ObservationID
WHERE o.HasComponents = TRUE;

-- d41c35ea-8922-4707-8738-88855a6c13b6
SELECT
    'Patient' AS Relationship,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.Observation o
LEFT ANTI JOIN workspace.silver.Patient p
    ON o.PatientID = p.PatientID

UNION ALL

SELECT
    'Encounter',
    COUNT(*)
FROM workspace.silver.Observation o
LEFT ANTI JOIN workspace.silver.Encounter e
    ON o.EncounterID = e.EncounterID
WHERE o.EncounterID IS NOT NULL;

-- 9049c3c9-998b-461d-8261-a956da21b3fc
SELECT
    TO_JSON(e.resource) AS MedicationRequestDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'MedicationRequest'
LIMIT 1;

-- 50890d4e-27a9-4265-9378-f9cbbc6f1cab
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
)
SELECT
    COUNT(*) AS TotalRecords,

    COUNT(r.dosageInstruction)
        AS RecordsWithDosage,

    MAX(SIZE(r.dosageInstruction))
        AS MaxDosageInstructions,

    MAX(
        ARRAY_MAX(
            TRANSFORM(
                r.dosageInstruction,
                d -> SIZE(d.doseAndRate)
            )
        )
    ) AS MaxDoseAndRate,

    COUNT(r.reasonReference)
        AS RecordsWithReason,

    MAX(SIZE(r.reasonReference))
        AS MaxReasonReferences

FROM MedicationRequests;

-- daa782df-38b9-4c98-b02e-dfe4af5ec268
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT MedicationRequestID) AS UniqueIDs
FROM workspace.silver.MedicationRequest;

-- 3947ef55-9952-45db-9bbe-3f19cbead25e
SELECT
    'Patient' AS Relationship,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.MedicationRequest m
LEFT ANTI JOIN workspace.silver.Patient p
    ON m.PatientID = p.PatientID

UNION ALL

SELECT
    'Encounter',
    COUNT(*)
FROM workspace.silver.MedicationRequest m
LEFT ANTI JOIN workspace.silver.Encounter e
    ON m.EncounterID = e.EncounterID
WHERE m.EncounterID IS NOT NULL

UNION ALL

SELECT
    'Provider',
    COUNT(*)
FROM workspace.silver.MedicationRequest m
LEFT ANTI JOIN workspace.silver.Provider p
    ON m.ProviderNPI = p.NPI
WHERE m.ProviderNPI IS NOT NULL

UNION ALL

SELECT
    'Reason Reference',
    COUNT(*)
FROM workspace.silver.MedicationRequest m
LEFT ANTI JOIN
(
    SELECT ConditionID AS ReferenceID
    FROM workspace.silver.Condition

    UNION ALL

    SELECT ObservationID AS ReferenceID
    FROM workspace.silver.Observation
) r
    ON m.ReasonReferenceID = r.ReferenceID
WHERE m.ReasonReferenceID IS NOT NULL;

-- fd450fce-fbd4-4fc7-ae4b-e1f7de28428b
SELECT
    TO_JSON(e.resource) AS MedicationDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Medication'
LIMIT 1;

-- 15424bd3-922e-473c-b2b8-a94ada5e66ee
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
    COUNT(*) AS TotalRecords,

    COUNT(DISTINCT r.id) AS UniqueIDs,

    COUNT(DISTINCT
        GET_JSON_OBJECT(r.code, '$.coding[0].code')
    ) AS UniqueMedicationCodes,

    COUNT(DISTINCT
        GET_JSON_OBJECT(r.code, '$.text')
    ) AS UniqueMedicationNames,

    COUNT(DISTINCT
        GET_JSON_OBJECT(r.code, '$.coding[0].system')
    ) AS UniqueCodingSystems

FROM Medications;

-- 551782ac-f706-4c7d-8606-6f1be443539e
WITH Medications AS
(
    SELECT
        GET_JSON_OBJECT(
            e.resource.code, '$.coding[0].code'
        ) AS MedicationCode,

        GET_JSON_OBJECT(
            e.resource.code, '$.text'
        ) AS MedicationName

    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Medication'
)
SELECT
    MedicationCode,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT MedicationName) AS UniqueNames,
    COLLECT_SET(MedicationName) AS MedicationNames
FROM Medications
GROUP BY MedicationCode
HAVING COUNT(DISTINCT MedicationName) > 1;

-- f3d6daa8-6aa1-42d3-a5aa-04c860c271a5
WITH Medications AS
(
    SELECT
        GET_JSON_OBJECT(
            e.resource.code, '$.coding[0].code'
        ) AS MedicationCode,

        GET_JSON_OBJECT(
            e.resource.code, '$.text'
        ) AS MedicationName

    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Medication'
)
SELECT
    MedicationCode,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT MedicationName) AS UniqueNames,
    COLLECT_SET(MedicationName) AS MedicationNames
FROM Medications
GROUP BY MedicationCode
HAVING COUNT(DISTINCT MedicationName) > 1;

-- 5a154e91-14a9-44ca-919d-387cef30fb9b
self._target(*self._args, **self._kwargs);

-- e590e0f3-121c-4a61-a17e-fde63605cd7a
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT MedicationID) AS UniqueIDs,
    COUNT(DISTINCT MedicationCode) AS UniqueMedicationCodes
FROM workspace.silver.Medication;

-- 10de172a-a07e-4477-a65f-a90e45d93ead
SELECT
    'Medication' AS Source,
    COUNT(DISTINCT CodingSystem, MedicationCode) AS UniqueCodes
FROM workspace.silver.Medication

UNION ALL

SELECT
    'MedicationRequest',
    COUNT(DISTINCT CodingSystem, MedicationCode)
FROM workspace.silver.MedicationRequest

UNION ALL

SELECT
    'Combined',
    COUNT(*)
FROM
(
    SELECT CodingSystem, MedicationCode
    FROM workspace.silver.Medication
    WHERE MedicationCode IS NOT NULL
      AND CodingSystem IS NOT NULL

    UNION

    SELECT CodingSystem, MedicationCode
    FROM workspace.silver.MedicationRequest
    WHERE MedicationCode IS NOT NULL
      AND CodingSystem IS NOT NULL
) m;

-- dc637df1-6230-4fe2-b13f-c5b11d40fb43
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT CodingSystem, MedicationCode)
        AS UniqueKeys
FROM workspace.silver.MedicationMaster;

-- 9057ee1b-200b-4463-aab2-af121cf5081a
SELECT
    'Medication' AS Source,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.Medication m
LEFT ANTI JOIN workspace.silver.MedicationMaster mm
    ON m.CodingSystem = mm.CodingSystem
    AND m.MedicationCode = mm.MedicationCode

UNION ALL

SELECT
    'MedicationRequest',
    COUNT(*)
FROM workspace.silver.MedicationRequest m
LEFT ANTI JOIN workspace.silver.MedicationMaster mm
    ON m.CodingSystem = mm.CodingSystem
    AND m.MedicationCode = mm.MedicationCode;

-- f4f758e1-90c8-4049-8216-6392dbce9ae6
SELECT
    m.MedicationCode,
    m.CodingSystem,
    m.MedicationName,
    COUNT(*) AS RecordCount
FROM workspace.silver.MedicationRequest m
LEFT ANTI JOIN workspace.silver.MedicationMaster mm
    ON m.CodingSystem = mm.CodingSystem
    AND m.MedicationCode = mm.MedicationCode
GROUP BY
    m.MedicationCode,
    m.CodingSystem,
    m.MedicationName
ORDER BY RecordCount DESC;

-- bbc1377e-51c1-40c2-884b-ed998753498f
SELECT
    TO_JSON(e.resource) AS MedicationRequestDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'MedicationRequest'
  AND e.resource.medicationCodeableConcept IS NULL
LIMIT 1;

-- 18685853-757e-4ccb-bcb0-ca62c70a8f4f
SELECT
    MedicationSource,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT MedicationRequestID) AS UniqueIDs,
    COUNT(MedicationCode) AS PopulatedCodes
FROM workspace.silver.MedicationRequest
GROUP BY MedicationSource;

-- e44d5dbd-2076-4b31-95e2-4a0246a60ff8
SELECT
    'MedicationRequest -> MedicationMaster' AS Validation,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.MedicationRequest r
LEFT ANTI JOIN workspace.silver.MedicationMaster m
    ON r.CodingSystem = m.CodingSystem
    AND r.MedicationCode = m.MedicationCode

UNION ALL

SELECT
    'MedicationRequest -> Medication',
    COUNT(*)
FROM workspace.silver.MedicationRequest r
LEFT ANTI JOIN workspace.silver.Medication m
    ON r.MedicationID = m.MedicationID
WHERE r.MedicationID IS NOT NULL

UNION ALL

SELECT
    'MedicationRequest -> Patient',
    COUNT(*)
FROM workspace.silver.MedicationRequest r
LEFT ANTI JOIN workspace.silver.Patient p
    ON r.PatientID = p.PatientID

UNION ALL

SELECT
    'MedicationRequest -> Encounter',
    COUNT(*)
FROM workspace.silver.MedicationRequest r
LEFT ANTI JOIN workspace.silver.Encounter e
    ON r.EncounterID = e.EncounterID
WHERE r.EncounterID IS NOT NULL

UNION ALL

SELECT
    'MedicationRequest -> Provider',
    COUNT(*)
FROM workspace.silver.MedicationRequest r
LEFT ANTI JOIN workspace.silver.Provider p
    ON r.ProviderNPI = p.NPI
WHERE r.ProviderNPI IS NOT NULL;

-- 916d804c-e274-4971-befa-b17838efa2ad
SELECT
    TO_JSON(e.resource) AS MedicationAdministrationDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'MedicationAdministration'
LIMIT 1;

-- 3ab541ba-b6fb-48df-8b65-ff52dba753fc
WITH Administrations AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'MedicationAdministration'
)
SELECT
    COUNT(*) AS TotalRecords,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.medicationCodeableConcept'
    )) AS EmbeddedMedication,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.medicationReference'
    )) AS ReferencedMedication,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.request'
    )) AS HasMedicationRequest,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.effectiveDateTime'
    )) AS HasEffectiveDateTime,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.effectivePeriod'
    )) AS HasEffectivePeriod,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.dosage'
    )) AS HasDosage,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.performer'
    )) AS HasPerformer

FROM Administrations;

-- 7595e557-99c6-40de-860f-7e7653b216b2
WITH Administrations AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'MedicationAdministration'
)
SELECT
    GET_JSON_OBJECT(RawJson, '$.id')
        AS MedicationAdministrationID,

    GET_JSON_OBJECT(RawJson, '$.medicationCodeableConcept.text')
        AS MedicationName,

    GET_JSON_OBJECT(RawJson, '$.dosage')
        AS DosageDetails

FROM Administrations
WHERE GET_JSON_OBJECT(RawJson, '$.dosage') IS NOT NULL;

-- 8826df2f-cf5d-4806-b238-00154e028a42
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT MedicationAdministrationID) AS UniqueIDs,
    COUNT(MedicationCode) AS PopulatedMedicationCodes,
    COUNT(AdministrationDateTime) AS PopulatedDates,
    COUNT(DoseQuantity) AS PopulatedDosages,
    COUNT(DoseUnit) AS PopulatedDoseUnits
FROM workspace.silver.MedicationAdministration;

-- d85bd401-0391-4da4-8c9c-60a361dffb6f
SELECT
    'MedicationAdministration -> MedicationMaster' AS Validation,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.MedicationAdministration a
LEFT ANTI JOIN workspace.silver.MedicationMaster m
    ON a.CodingSystem = m.CodingSystem
    AND a.MedicationCode = m.MedicationCode

UNION ALL

SELECT
    'MedicationAdministration -> Patient',
    COUNT(*)
FROM workspace.silver.MedicationAdministration a
LEFT ANTI JOIN workspace.silver.Patient p
    ON a.PatientID = p.PatientID

UNION ALL

SELECT
    'MedicationAdministration -> Encounter',
    COUNT(*)
FROM workspace.silver.MedicationAdministration a
LEFT ANTI JOIN workspace.silver.Encounter e
    ON a.EncounterID = e.EncounterID
WHERE a.EncounterID IS NOT NULL

UNION ALL

SELECT
    'MedicationAdministration -> ReasonReference',
    COUNT(*)
FROM workspace.silver.MedicationAdministration a
LEFT ANTI JOIN
(
    SELECT ConditionID AS ReferenceID
    FROM workspace.silver.Condition

    UNION

    SELECT ObservationID
    FROM workspace.silver.Observation
) r
    ON a.ReasonReferenceID = r.ReferenceID
WHERE a.ReasonReferenceID IS NOT NULL;

-- 940bf1df-ff1c-4dea-a1a7-47adb6ad8f8d
SELECT
    TO_JSON(e.resource) AS ClaimDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'Claim'
LIMIT 1;

-- 2b021262-6d91-457e-97ca-0e300414a7f6
WITH Claims AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Claim'
)
SELECT
    COUNT(*) AS TotalClaims,

    COUNT(DISTINCT GET_JSON_OBJECT(
        RawJson, '$.id'
    )) AS UniqueClaims,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.item'
    )) AS HasItems,

    MAX(JSON_ARRAY_LENGTH(GET_JSON_OBJECT(
        RawJson, '$.item'
    ))) AS MaxItems,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.diagnosis'
    )) AS HasDiagnosis,

    MAX(JSON_ARRAY_LENGTH(GET_JSON_OBJECT(
        RawJson, '$.diagnosis'
    ))) AS MaxDiagnoses,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.procedure'
    )) AS HasProcedure,

    MAX(JSON_ARRAY_LENGTH(GET_JSON_OBJECT(
        RawJson, '$.procedure'
    ))) AS MaxProcedures,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.insurance'
    )) AS HasInsurance,

    MAX(JSON_ARRAY_LENGTH(GET_JSON_OBJECT(
        RawJson, '$.insurance'
    ))) AS MaxInsurance,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.careTeam'
    )) AS HasCareTeam,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.supportingInfo'
    )) AS HasSupportingInfo

FROM Claims;

-- 001c0ab6-bbe6-4c38-80f0-0995bcec7577
WITH Claims AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Claim'
)
SELECT RawJson AS ClaimDetails
FROM Claims
WHERE GET_JSON_OBJECT(RawJson, '$.diagnosis') IS NOT NULL
  AND GET_JSON_OBJECT(RawJson, '$.procedure') IS NOT NULL
  AND GET_JSON_OBJECT(RawJson, '$.supportingInfo') IS NOT NULL
  AND JSON_ARRAY_LENGTH(
        GET_JSON_OBJECT(RawJson, '$.item')
      ) BETWEEN 2 AND 5
LIMIT 1;

-- 2e2ee8e1-520d-403f-9347-04cd1696f850
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ClaimID) AS UniqueIDs,
    COUNT(PatientID) AS PopulatedPatientIDs,
    COUNT(OrganizationID) AS PopulatedOrganizationIDs,
    COUNT(LocationID) AS PopulatedLocationIDs,
    COUNT(InsuranceName) AS PopulatedInsuranceNames,
    COUNT(TotalAmount) AS PopulatedAmounts,
    COUNT(DISTINCT Currency) AS UniqueCurrencies
FROM workspace.silver.Claim;

-- 23d19b60-0506-48f0-a814-7eaa87af7536
SELECT
    ClaimType,
    CASE
        WHEN LocationID IS NULL THEN 'Missing'
        ELSE 'Populated'
    END AS LocationStatus,
    COUNT(*) AS RecordCount,
    SUM(TotalAmount) AS TotalBilledAmount
FROM workspace.silver.Claim
GROUP BY
    ClaimType,
    CASE
        WHEN LocationID IS NULL THEN 'Missing'
        ELSE 'Populated'
    END
ORDER BY ClaimType, LocationStatus;

-- 10cd5825-938c-434f-97a8-fc6c30b016d5
WITH Claims AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Claim'
),
ClaimItems AS
(
    SELECT
        GET_JSON_OBJECT(RawJson, '$.id') AS ClaimID,
        ItemJson
    FROM Claims
    LATERAL VIEW EXPLODE(
        FROM_JSON(
            GET_JSON_OBJECT(RawJson, '$.item'),
            'ARRAY<STRING>'
        )
    ) AS ItemJson
)
SELECT
    COUNT(*) AS TotalItems,

    COUNT(DISTINCT ClaimID) AS UniqueClaims,

    COUNT(GET_JSON_OBJECT(
        ItemJson, '$.net.value'
    )) AS HasNetAmount,

    MAX(JSON_ARRAY_LENGTH(GET_JSON_OBJECT(
        ItemJson, '$.diagnosisSequence'
    ))) AS MaxDiagnosisReferences,

    MAX(JSON_ARRAY_LENGTH(GET_JSON_OBJECT(
        ItemJson, '$.procedureSequence'
    ))) AS MaxProcedureReferences,

    MAX(JSON_ARRAY_LENGTH(GET_JSON_OBJECT(
        ItemJson, '$.informationSequence'
    ))) AS MaxInformationReferences,

    MAX(JSON_ARRAY_LENGTH(GET_JSON_OBJECT(
        ItemJson, '$.encounter'
    ))) AS MaxEncounterReferences

FROM ClaimItems;

-- 29d6dabd-3bac-447b-a8cc-3c2c08d6c670
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ClaimID, ItemSequence) AS UniqueKeys,
    COUNT(DISTINCT ClaimID) AS UniqueClaims,
    COUNT(NetAmount) AS PopulatedAmounts,
    COUNT(*) - COUNT(NetAmount) AS MissingAmounts
FROM workspace.silver.ClaimItem;

-- 97879d72-0ddd-40e2-b048-b437fccf7d34
WITH ItemTotals AS
(
    SELECT
        ClaimID,
        COUNT(*) AS ItemCount,
        COUNT(NetAmount) AS BilledItemCount,
        SUM(NetAmount) AS DetailAmount
    FROM workspace.silver.ClaimItem
    GROUP BY ClaimID
),
Reconciliation AS
(
    SELECT
        c.ClaimID,
        c.ClaimType,
        c.TotalAmount AS HeaderAmount,
        i.DetailAmount,
        c.TotalAmount - i.DetailAmount AS Difference,

        CASE
            WHEN i.ClaimID IS NULL
                THEN 'Missing Detail'
            WHEN i.DetailAmount IS NULL
                THEN 'Missing Detail Amount'
            WHEN c.TotalAmount IS NULL
                THEN 'Missing Header Amount'
            WHEN c.TotalAmount = i.DetailAmount
                THEN 'Reconciled'
            ELSE 'Mismatch'
        END AS ReconciliationStatus

    FROM workspace.silver.Claim c
    LEFT JOIN ItemTotals i
        ON c.ClaimID = i.ClaimID
)
SELECT
    ClaimType,
    ReconciliationStatus,
    COUNT(*) AS ClaimCount,
    SUM(HeaderAmount) AS TotalHeaderAmount,
    SUM(DetailAmount) AS TotalDetailAmount,
    SUM(Difference) AS TotalDifference
FROM Reconciliation
GROUP BY
    ClaimType,
    ReconciliationStatus
ORDER BY
    ClaimType,
    ReconciliationStatus;

-- 38e9c212-437b-41e3-91a2-85e155bb3be0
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
SELECT RawJson AS PharmacyClaimDetails
FROM Claims
WHERE GET_JSON_OBJECT(
    r.type, '$.coding[0].code'
) = 'pharmacy'
LIMIT 1;

-- a9355421-2eba-4cec-a8b8-0873d2e8823f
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
),
PharmacyClaims AS
(
    SELECT
        r.id AS ClaimID,

        REGEXP_REPLACE(
            GET_JSON_OBJECT(
                RawJson, '$.prescription.reference'
            ),
            '^urn:uuid:', ''
        ) AS MedicationRequestID,

        JSON_ARRAY_LENGTH(
            GET_JSON_OBJECT(RawJson, '$.item')
        ) AS ItemCount,

        TRY_CAST(
            GET_JSON_OBJECT(r.total, '$.value')
            AS DECIMAL(18,2)
        ) AS TotalAmount

    FROM Claims
    WHERE GET_JSON_OBJECT(
        r.type, '$.coding[0].code'
    ) = 'pharmacy'
)
SELECT
    COUNT(*) AS TotalClaims,
    COUNT(MedicationRequestID) AS PopulatedPrescriptions,
    COUNT(DISTINCT MedicationRequestID) AS UniquePrescriptions,
    MIN(ItemCount) AS MinItems,
    MAX(ItemCount) AS MaxItems,
    COUNT(TotalAmount) AS PopulatedAmounts,
    SUM(TotalAmount) AS TotalBilledAmount
FROM PharmacyClaims;

-- fd6f817b-cacc-4978-a342-1bd9d51fc357
SELECT
    'Claim -> MedicationRequest' AS Validation,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.Claim c
LEFT ANTI JOIN workspace.silver.MedicationRequest m
    ON c.MedicationRequestID = m.MedicationRequestID
WHERE c.ClaimType = 'pharmacy'

UNION ALL

SELECT
    'MedicationRequest -> Pharmacy Claim',
    COUNT(*)
FROM workspace.silver.MedicationRequest m
LEFT ANTI JOIN workspace.silver.Claim c
    ON m.MedicationRequestID = c.MedicationRequestID
    AND c.ClaimType = 'pharmacy';

-- 73095b3d-97aa-4d8e-a9ef-132c57f01028
WITH Claims AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Claim'
)
SELECT
    GET_JSON_OBJECT(RawJson, '$.id') AS ClaimID,
    GET_JSON_OBJECT(RawJson, '$.diagnosis') AS DiagnosisDetails
FROM Claims
WHERE JSON_ARRAY_LENGTH(
    GET_JSON_OBJECT(RawJson, '$.diagnosis')
) > 1
LIMIT 5;

-- 1ebd8af0-72e2-4ee2-969c-32a3182b366a
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ClaimID, DiagnosisSequence) AS UniqueKeys,
    COUNT(DISTINCT ClaimID) AS UniqueClaims,
    COUNT(ConditionID) AS PopulatedConditions,
    COUNT(DISTINCT ConditionID) AS UniqueConditions
FROM workspace.silver.ClaimDiagnosis;

-- 18d1b38f-ecff-4ad2-a43d-dadaa298b429
SELECT
    'ClaimDiagnosis -> Claim' AS Validation,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.ClaimDiagnosis d
LEFT ANTI JOIN workspace.silver.Claim c
    ON d.ClaimID = c.ClaimID

UNION ALL

SELECT
    'ClaimDiagnosis -> Condition',
    COUNT(*)
FROM workspace.silver.ClaimDiagnosis d
LEFT ANTI JOIN workspace.silver.Condition c
    ON d.ConditionID = c.ConditionID

UNION ALL

SELECT
    'ClaimItem -> ClaimDiagnosis',
    COUNT(*)
FROM workspace.silver.ClaimItem i
LEFT ANTI JOIN workspace.silver.ClaimDiagnosis d
    ON i.ClaimID = d.ClaimID
    AND i.DiagnosisSequence = d.DiagnosisSequence
WHERE i.DiagnosisSequence IS NOT NULL;

-- b3ce55ed-d2c2-4b76-a223-acf11dbc48f7
WITH Claims AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Claim'
)
SELECT
    GET_JSON_OBJECT(RawJson, '$.id') AS ClaimID,
    GET_JSON_OBJECT(RawJson, '$.procedure') AS ProcedureDetails
FROM Claims
WHERE JSON_ARRAY_LENGTH(
    GET_JSON_OBJECT(RawJson, '$.procedure')
) > 1
LIMIT 5;

-- 6b30f391-fdb5-469a-9bd0-ae2844cff8c0
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ClaimID, ProcedureSequence) AS UniqueKeys,
    COUNT(DISTINCT ClaimID) AS UniqueClaims,
    COUNT(ProcedureID) AS PopulatedProcedures,
    COUNT(DISTINCT ProcedureID) AS UniqueProcedures
FROM workspace.silver.ClaimProcedure;

-- 5988cd54-de99-438b-ad2d-6667d18c1b62
SELECT
    'ClaimProcedure -> Claim' AS Validation,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.ClaimProcedure p
LEFT ANTI JOIN workspace.silver.Claim c
    ON p.ClaimID = c.ClaimID

UNION ALL

SELECT
    'ClaimProcedure -> Procedure',
    COUNT(*)
FROM workspace.silver.ClaimProcedure cp
LEFT ANTI JOIN workspace.silver.Procedure p
    ON cp.ProcedureID = p.ProcedureID

UNION ALL

SELECT
    'ClaimItem -> ClaimProcedure',
    COUNT(*)
FROM workspace.silver.ClaimItem i
LEFT ANTI JOIN workspace.silver.ClaimProcedure p
    ON i.ClaimID = p.ClaimID
    AND i.ProcedureSequence = p.ProcedureSequence
WHERE i.ProcedureSequence IS NOT NULL;

-- be400149-517e-4eb2-877e-c2caf521bd7e
WITH Claims AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Claim'
)
SELECT
    GET_JSON_OBJECT(RawJson, '$.id') AS ClaimID,
    GET_JSON_OBJECT(
        RawJson, '$.supportingInfo'
    ) AS SupportingInfoDetails
FROM Claims
WHERE JSON_ARRAY_LENGTH(
    GET_JSON_OBJECT(RawJson, '$.supportingInfo')
) > 1
LIMIT 5;

-- 30ba3425-46a3-4c29-8ce3-354d141eab26
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ClaimID, InformationSequence) AS UniqueKeys,
    COUNT(DISTINCT ClaimID) AS UniqueClaims,
    COUNT(CategoryCode) AS PopulatedCategories,
    COUNT(DISTINCT CategoryCode) AS UniqueCategories,
    COUNT(DISTINCT CategoryCodingSystem) AS UniqueCodingSystems
FROM workspace.silver.ClaimSupportingInfo;

-- c71295fd-f324-41ef-8419-ff5738865a96
SELECT
    'ClaimSupportingInfo -> Claim' AS Validation,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.ClaimSupportingInfo s
LEFT ANTI JOIN workspace.silver.Claim c
    ON s.ClaimID = c.ClaimID

UNION ALL

SELECT
    'ClaimItem -> ClaimSupportingInfo',
    COUNT(*)
FROM workspace.silver.ClaimItem i
LEFT ANTI JOIN workspace.silver.ClaimSupportingInfo s
    ON i.ClaimID = s.ClaimID
    AND i.InformationSequence = s.InformationSequence
WHERE i.InformationSequence IS NOT NULL;

-- 67ec5d9e-d678-489d-b8c5-2051837a8e2f
SELECT
    'ClaimSupportingInfo -> Claim' AS Validation,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.ClaimSupportingInfo s
LEFT ANTI JOIN workspace.silver.Claim c
    ON s.ClaimID = c.ClaimID

UNION ALL

SELECT
    'ClaimItem -> ClaimSupportingInfo',
    COUNT(*)
FROM workspace.silver.ClaimItem i
LEFT ANTI JOIN workspace.silver.ClaimSupportingInfo s
    ON i.ClaimID = s.ClaimID
    AND i.InformationSequence = s.InformationSequence
WHERE i.InformationSequence IS NOT NULL;

-- 780827ca-569c-4db6-a606-b2e6d47d9c2a
SELECT
    CategoryCode,
    CategoryCodingSystem,
    COUNT(*) AS RecordCount
FROM workspace.silver.ClaimSupportingInfo
GROUP BY
    CategoryCode,
    CategoryCodingSystem
ORDER BY RecordCount DESC;

-- 3718927a-009f-4fec-8bbe-720d0e9cce76
SELECT
    TO_JSON(e.resource) AS ExplanationOfBenefitDetails
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'ExplanationOfBenefit'
LIMIT 1;

-- 19541de0-2624-4196-8227-d89a2a0bc1eb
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
    COUNT(*) AS TotalRecords,

    COUNT(DISTINCT r.id) AS UniqueEOBs,

    COUNT(
        GET_JSON_OBJECT(RawJson, '$.claim.reference')
    ) AS HasClaimReference,

    COUNT(DISTINCT
        GET_JSON_OBJECT(RawJson, '$.claim.reference')
    ) AS UniqueClaimReferences,

    COUNT(
        GET_JSON_OBJECT(RawJson, '$.payment.amount.value')
    ) AS HasPaymentAmount,

    COUNT(
        GET_JSON_OBJECT(RawJson, '$.provider.reference')
    ) AS HasProvider,

    COUNT(
        GET_JSON_OBJECT(RawJson, '$.item')
    ) AS HasItems,

    MAX(JSON_ARRAY_LENGTH(
        GET_JSON_OBJECT(RawJson, '$.item')
    )) AS MaxItems,

    COUNT(r.total) AS HasTotals,

    MAX(JSON_ARRAY_LENGTH(r.total)) AS MaxTotals,

    COUNT(
        GET_JSON_OBJECT(RawJson, '$.careTeam')
    ) AS HasCareTeam,

    MAX(JSON_ARRAY_LENGTH(
        GET_JSON_OBJECT(RawJson, '$.careTeam')
    )) AS MaxCareTeam,

    MAX(JSON_ARRAY_LENGTH(
        GET_JSON_OBJECT(RawJson, '$.insurance')
    )) AS MaxInsurance,

    MAX(JSON_ARRAY_LENGTH(
        GET_JSON_OBJECT(RawJson, '$.contained')
    )) AS MaxContained

FROM EOB;

-- aeb1fb43-90af-431b-b1a9-e601c2325dba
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

    GET_JSON_OBJECT(
        r.type, '$.coding[0].code'
    ) AS ClaimType,

    SUBSTRING_INDEX(
        GET_JSON_OBJECT(RawJson, '$.provider.reference'),
        '?', 1
    ) AS ProviderResourceType,

    GET_JSON_OBJECT(
        r.total, '$[0].category.coding[0].code'
    ) AS TotalCategory,

    GET_JSON_OBJECT(
        RawJson, '$.payment.amount.currency'
    ) AS PaymentCurrency

FROM EOB;

-- d7d8b173-fa43-4a5c-a48d-2a51b9e77d9f
SELECT
    GET_JSON_OBJECT(
        e.resource.type, '$.coding[0].code'
    ) AS ClaimType,

    SUBSTRING_INDEX(
        GET_JSON_OBJECT(
            TO_JSON(e.resource), '$.provider.reference'
        ), '?', 1
    ) AS ProviderResourceType,

    GET_JSON_OBJECT(
        e.resource.total, '$[0].category.coding[0].code'
    ) AS TotalCategory,

    GET_JSON_OBJECT(
        TO_JSON(e.resource), '$.payment.amount.currency'
    ) AS PaymentCurrency,

    COUNT(*) AS RecordCount

FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
    format => 'json',
    multiLine => true
)
LATERAL VIEW EXPLODE(entry) AS e
WHERE e.resource.resourceType = 'ExplanationOfBenefit'
GROUP BY 1, 2, 3, 4
ORDER BY 1;

-- 1ed3c538-f518-47e7-ae6d-b0561bbfcf9e
WITH EOB AS
(
    SELECT
        e.resource.id AS EOBID,
        REGEXP_REPLACE(
            GET_JSON_OBJECT(
                TO_JSON(e.resource),
                '$.claim.reference'
            ),
            '^urn:uuid:',
            ''
        ) AS ClaimID
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'ExplanationOfBenefit'
)
SELECT
    COUNT(*) AS TotalEOB,
    COUNT(DISTINCT e.EOBID) AS UniqueEOB,
    COUNT(DISTINCT e.ClaimID) AS UniqueClaims,
    COUNT(c.ClaimID) AS MatchedClaims,
    SUM(CASE WHEN c.ClaimID IS NULL
        THEN 1 ELSE 0 END) AS UnmatchedClaims
FROM EOB e
LEFT JOIN workspace.silver.Claim c
    ON e.ClaimID = c.ClaimID;

-- 16cfacb0-9dcb-4672-9617-49fb63dea069
WITH EOB AS
(
    SELECT TO_JSON(e.resource) AS RawJson
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'ExplanationOfBenefit'
)
SELECT
    COUNT(*) AS TotalEOB,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.payment.amount.value'
    )) AS HasPaymentAmount,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.payment.date'
    )) AS HasPaymentDate,

    COUNT(GET_JSON_OBJECT(
        RawJson, '$.outcome'
    )) AS HasOutcome,

    SUM(TRY_CAST(GET_JSON_OBJECT(
        RawJson, '$.payment.amount.value'
    ) AS DECIMAL(18,2))) AS TotalPaymentAmount,

    MAX(JSON_ARRAY_LENGTH(GET_JSON_OBJECT(
        RawJson, '$.total'
    ))) AS MaxTotalCategories

FROM EOB;

-- 57286f34-8716-4047-8a88-3595bff3a56f
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT EOBID) AS UniqueEOBs,
    COUNT(DISTINCT ClaimID) AS UniqueClaims,
    COUNT(PatientID) AS PopulatedPatients,
    COUNT(ProviderNPI) AS PopulatedProviders,
    COUNT(LocationID) AS PopulatedLocations,
    COUNT(SubmittedAmount) AS PopulatedSubmittedAmounts,
    COUNT(PaymentAmount) AS PopulatedPaymentAmounts,
    SUM(SubmittedAmount) AS TotalSubmittedAmount,
    SUM(PaymentAmount) AS TotalPaymentAmount
FROM workspace.silver.ExplanationOfBenefit;

-- 570926f8-62ff-47f6-b465-471639d9abc6
SELECT
    'EOB -> Claim' AS Validation,
    COUNT(*) AS OrphanedRecords
FROM workspace.silver.ExplanationOfBenefit e
LEFT ANTI JOIN workspace.silver.Claim c
    ON e.ClaimID = c.ClaimID

UNION ALL

SELECT
    'EOB -> Patient',
    COUNT(*)
FROM workspace.silver.ExplanationOfBenefit e
LEFT ANTI JOIN workspace.silver.Patient p
    ON e.PatientID = p.PatientID

UNION ALL

SELECT
    'EOB -> Provider',
    COUNT(*)
FROM workspace.silver.ExplanationOfBenefit e
LEFT ANTI JOIN workspace.silver.Provider p
    ON e.ProviderNPI = p.NPI

UNION ALL

SELECT
    'EOB -> Location',
    COUNT(*)
FROM workspace.silver.ExplanationOfBenefit e
LEFT ANTI JOIN workspace.silver.Location l
    ON e.LocationID = l.LocationID
WHERE e.LocationID IS NOT NULL

UNION ALL

SELECT
    'EOB CareTeam -> Provider',
    COUNT(*)
FROM workspace.silver.ExplanationOfBenefit e
LEFT ANTI JOIN workspace.silver.Provider p
    ON e.CareTeamProviderNPI = p.NPI
WHERE e.CareTeamProviderNPI IS NOT NULL;

-- e0af2627-c980-45c1-a893-47b134e5196f
SELECT
    c.ClaimType,
    COUNT(*) AS TotalClaims,

    SUM(c.TotalAmount) AS ClaimSubmittedAmount,
    SUM(e.SubmittedAmount) AS EOBSubmittedAmount,
    SUM(e.PaymentAmount) AS EOBPaymentAmount,

    SUM(c.TotalAmount - e.SubmittedAmount)
        AS SubmittedDifference,

    SUM(e.SubmittedAmount - e.PaymentAmount)
        AS SubmittedMinusPaid,

    SUM(CASE
        WHEN c.TotalAmount = e.SubmittedAmount
        THEN 1 ELSE 0
    END) AS MatchedAmounts,

    SUM(CASE
        WHEN c.TotalAmount <> e.SubmittedAmount
        THEN 1 ELSE 0
    END) AS MismatchedAmounts

FROM workspace.silver.Claim c

INNER JOIN workspace.silver.ExplanationOfBenefit e
    ON c.ClaimID = e.ClaimID

GROUP BY c.ClaimType
ORDER BY c.ClaimType;
