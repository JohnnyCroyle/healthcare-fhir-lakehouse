-- Historical record only. Do not execute as a batch. Includes exploratory queries and destructive replacements.

-- 001 | 2026-12-02T15:34:49.936+00:00 | FINISHED | 5ee52d00-2894-4670-bc7f-2ad19ce48406
SELECT
    CURRENT_DATE() AS Today,
    CURRENT_CATALOG() AS CatalogName,
    CURRENT_SCHEMA() AS SchemaName;

-- 002 | 2026-12-02T15:36:57.005+00:00 | FINISHED | cc95e6c4-1e49-40ef-a0cc-c7b1099091ac
SELECT
    CURRENT_DATE() AS Today,
    CURRENT_CATALOG() AS CatalogName,
    CURRENT_SCHEMA() AS SchemaName;

-- 003 | 2026-12-02T15:37:00.441+00:00 | FINISHED | b6a9ea03-3c6a-4b2e-8d92-37bd807723fd
SELECT
    CURRENT_DATE() AS Today,
    CURRENT_CATALOG() AS CatalogName,
    CURRENT_SCHEMA() AS SchemaName;

-- 004 | 2026-12-02T15:38:33.764+00:00 | FINISHED | d4b329aa-37cc-4b55-a3be-d97fa4c06fe9
SELECT
    CURRENT_DATE() AS Today,
    CURRENT_CATALOG() AS CatalogName,
    CURRENT_SCHEMA() AS SchemaName;

-- 005 | 2026-12-02T15:38:58.594+00:00 | FINISHED | 0c9f518a-dbce-4081-bea8-590ad11ad09a
SHOW CATALOGS;

-- 006 | 2026-12-02T15:40:43.385+00:00 | FINISHED | 591f2cf6-4c45-487d-ae3b-b63b843b0bf0
SHOW SCHEMAS IN workspace;

-- 007 | 2026-12-02T15:41:14.386+00:00 | FINISHED | 19f4937d-3dda-4222-a686-53967aaef102
CREATE SCHEMA IF NOT EXISTS workspace.bronze;

-- 008 | 2026-12-02T15:41:35.081+00:00 | FINISHED | f834daac-244f-497d-83f9-0d3fdf15d27e
SHOW SCHEMAS IN workspace;

-- 009 | 2026-12-02T15:41:55.981+00:00 | FINISHED | b4b86d3c-2394-47eb-bdb4-bda3dbb90b82
CREATE SCHEMA IF NOT EXISTS workspace.silver;

-- 010 | 2026-12-02T15:41:56.324+00:00 | FINISHED | 67222505-18df-403e-8217-ebbcb2dec265
CREATE SCHEMA IF NOT EXISTS workspace.gold;

-- 011 | 2026-12-02T15:42:17.529+00:00 | FINISHED | d727abdb-8e30-4bb0-bd90-61a72044201d
SHOW SCHEMAS IN workspace;

-- 012 | 2026-12-02T15:53:09.041+00:00 | FINISHED | db339276-2255-45de-ad74-02de73228be8
SELECT *
FROM read_files(
    '/Volumes/shaip_electronic_health_records_ehr_data_cardiology/electronic_health_records/cardiology/',
    format => 'text',
    wholeText => true
)
LIMIT 5;

-- 013 | 2026-12-02T16:02:13.787+00:00 | FINISHED | 7ea55949-101b-4d0d-810e-e8d4807321fa
SHOW SCHEMAS IN databricks_fhir_r4_synthetic_data;

-- 014 | 2026-12-02T16:06:05.251+00:00 | FINISHED | f7f9f48d-a255-43e2-a188-b4500e9eb404
CREATE VOLUME IF NOT EXISTS workspace.bronze.fhir_raw;

-- 015 | 2026-12-02T16:38:21.565+00:00 | FINISHED | bd736e4a-8763-4d19-b578-2c4d8b132675
SHOW SCHEMAS IN workspace;

-- 016 | 2026-12-02T16:38:50.521+00:00 | FINISHED | bfb26b00-ea8e-4136-93d4-9ede1cdced4f
SELECT *
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/',
    format => 'json',
    multiLine => true
)
LIMIT 5;

-- 017 | 2026-12-02T16:39:20.403+00:00 | FINISHED | 9bc2b5dc-a42d-4a59-9cad-7998db9afbed
SELECT *
FROM read_files(
    '/Volumes/workspace/bronze/fhir_raw/',
    format => 'json',
    multiLine => true
)
LIMIT 5;

-- 018 | 2026-12-02T16:39:27.970+00:00 | FINISHED | 50c773ec-7229-457f-9b2b-d98d48dd1ce4
self._target(*self._args, **self._kwargs);

-- 019 | 2026-12-02T16:40:01.888+00:00 | FINISHED | 0dd549fc-70e6-404e-bc79-655292c2c7b1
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

-- 020 | 2026-12-02T16:40:24.605+00:00 | FINISHED | cd4b302b-c9a1-4907-bade-76e3ddefd635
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

-- 021 | 2026-12-02T16:40:43.015+00:00 | FINISHED | dac79094-c47e-4414-a379-9456baa0ebdb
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

-- 022 | 2026-12-02T16:40:48.149+00:00 | FINISHED | 2c15189c-7493-49f3-bbd1-d1d097b6b393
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

-- 023 | 2026-12-02T16:50:56.757+00:00 | FINISHED | a05f71fb-35ee-4baa-8a82-1c1c3367beaa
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

-- 024 | 2026-12-02T16:52:57.326+00:00 | FINISHED | 2f6423be-5af5-4ce1-89f7-36f534742416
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

-- 025 | 2026-12-02T16:56:17.641+00:00 | FINISHED | 717ea072-d419-4ee2-8da6-4c1597535335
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

-- 026 | 2026-12-02T16:59:14.606+00:00 | FINISHED | efbc160d-21fe-42cd-a5c4-519400d49ee0
CREATE OR REPLACE TABLE workspace.silver.Patient
USING DELTA
AS
WITH Patients AS
(
    SELECT e.resource AS p
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Patient'
)
SELECT
    p.id AS PatientID,

    TRY_ELEMENT_AT(
        FILTER(p.identifier, x ->
            x.system = 'http://hospital.smarthealthit.org'), 1
    ).value AS MRN,

    GET_JSON_OBJECT(p.name, '$[0].prefix[0]') AS Prefix,
    GET_JSON_OBJECT(p.name, '$[0].given[0]') AS FirstName,
    GET_JSON_OBJECT(p.name, '$[0].given[1]') AS MiddleName,
    GET_JSON_OBJECT(p.name, '$[0].family') AS LastName,

    TRY_CAST(p.birthDate AS DATE) AS DateOfBirth,
    p.gender AS Gender,

    TRY_ELEMENT_AT(
        FILTER(p.extension, x ->
            x.url LIKE '%us-core-birthsex'), 1
    ).valueCode AS BirthSex,

    p.maritalStatus.text AS MaritalStatus,

    TRY_ELEMENT_AT(
        FILTER(
            TRY_ELEMENT_AT(
                FILTER(p.extension, x ->
                    x.url LIKE '%us-core-race'), 1
            ).extension,
            x -> x.url = 'text'
        ), 1
    ).valueString AS Race,

    TRY_ELEMENT_AT(
        FILTER(
            TRY_ELEMENT_AT(
                FILTER(p.extension, x ->
                    x.url LIKE '%us-core-ethnicity'), 1
            ).extension,
            x -> x.url = 'text'
        ), 1
    ).valueString AS Ethnicity,

    TRY_ELEMENT_AT(p.communication, 1).language.text AS Language,

    GET_JSON_OBJECT(p.address, '$[0].line[0]') AS Address,
    GET_JSON_OBJECT(p.address, '$[0].city') AS City,
    GET_JSON_OBJECT(p.address, '$[0].state') AS State,
    GET_JSON_OBJECT(p.address, '$[0].postalCode') AS ZipCode,
    GET_JSON_OBJECT(p.address, '$[0].country') AS Country,

    TRY_ELEMENT_AT(
        FILTER(p.telecom, x -> x.system = 'phone'), 1
    ).value AS Phone,

    TRY_ELEMENT_AT(
        FILTER(p.extension, x ->
            x.url LIKE '%patient-birthPlace'), 1
    ).valueAddress.city AS BirthCity,

    TRY_ELEMENT_AT(
        FILTER(p.extension, x ->
            x.url LIKE '%patient-birthPlace'), 1
    ).valueAddress.state AS BirthState,

    TRY_ELEMENT_AT(
        FILTER(p.extension, x ->
            x.url LIKE '%patient-birthPlace'), 1
    ).valueAddress.country AS BirthCountry,

    TRY_ELEMENT_AT(
        FILTER(p.extension, x ->
            x.url LIKE '%patient-mothersMaidenName'), 1
    ).valueString AS MothersMaidenName,

    p.multipleBirthBoolean AS MultipleBirth,

    TRY_CAST(
        GET_JSON_OBJECT(
            p.address,
            '$[0].extension[0].extension[0].valueDecimal'
        ) AS DOUBLE
    ) AS Latitude,

    TRY_CAST(
        GET_JSON_OBJECT(
            p.address,
            '$[0].extension[0].extension[1].valueDecimal'
        ) AS DOUBLE
    ) AS Longitude

FROM Patients;

-- 027 | 2026-12-02T17:04:46.784+00:00 | FINISHED | 5cbac52d-1e04-40bf-82d4-9b803ecd52e0
SELECT *
FROM workspace.silver.Patient;

-- 028 | 2026-12-02T17:05:05.169+00:00 | FINISHED | 543a2de9-3815-457d-af82-33afadb812bf
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT PatientID) AS UniquePatients
FROM workspace.silver.Patient;

-- 029 | 2026-12-02T17:07:05.393+00:00 | FINISHED | fbcbc2ae-a11b-43e8-b1f9-d728bba0fb4a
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

-- 030 | 2026-12-02T17:08:25.313+00:00 | FINISHED | 8afc4f75-e84d-4b70-95cf-95e16788e2eb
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
    ).display AS ReasonForVisit

FROM Encounters;

-- 031 | 2026-12-02T17:11:53.988+00:00 | FINISHED | 3d0586fb-7e62-47b0-8dbe-b569eae34056
SELECT *
FROM workspace.silver.Encounter
LIMIT 20;

-- 032 | 2026-12-02T17:12:34.730+00:00 | FINISHED | e7a5db97-8f16-43b9-b6b4-690c5945d044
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

-- 033 | 2026-12-02T17:15:04.673+00:00 | FINISHED | f868b3ed-f219-45f5-a9d6-c4e494d6b772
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

-- 034 | 2026-12-02T17:18:06.908+00:00 | FINISHED | 68c34f9c-47c1-4b4c-8fcf-d18149f1dd5e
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

-- 035 | 2026-12-02T17:19:05.592+00:00 | FINISHED | 00b6d7dc-e624-4c4d-97df-22fc5237601e
CREATE OR REPLACE TABLE workspace.silver.Provider
USING DELTA
AS
WITH Providers AS
(
    SELECT e.resource AS r
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Practitioner'
)
SELECT
    r.id AS ProviderID,

    TRY_ELEMENT_AT(
        FILTER(r.identifier, x ->
            x.system = 'http://hl7.org/fhir/sid/us-npi'),
        1
    ).value AS NPI,

    GET_JSON_OBJECT(r.name, '$[0].prefix[0]') AS Prefix,
    GET_JSON_OBJECT(r.name, '$[0].given[0]') AS FirstName,
    GET_JSON_OBJECT(r.name, '$[0].family') AS LastName,

    r.gender AS Gender,
    r.active AS IsActive,

    GET_JSON_OBJECT(r.address, '$[0].line[0]') AS Address,
    GET_JSON_OBJECT(r.address, '$[0].city') AS City,
    GET_JSON_OBJECT(r.address, '$[0].state') AS State,
    GET_JSON_OBJECT(r.address, '$[0].postalCode') AS ZipCode,
    GET_JSON_OBJECT(r.address, '$[0].country') AS Country,

    TRY_ELEMENT_AT(
        FILTER(r.telecom, x -> x.system = 'email'),
        1
    ).value AS Email

FROM Providers;

-- 036 | 2026-12-02T17:19:25.499+00:00 | FINISHED | 09d37d09-14ed-429d-87ca-5888e8714d43
SELECT *
FROM workspace.silver.Provider;

-- 037 | 2026-12-02T17:19:50.034+00:00 | FINISHED | 32c32e39-4daf-461c-bd6d-80b774e6edb0
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ProviderID) AS UniqueProviderIDs,
    COUNT(DISTINCT NPI) AS UniqueNPIs
FROM workspace.silver.Provider;

-- 038 | 2026-12-02T17:20:07.264+00:00 | FINISHED | b47c88c5-654b-4e56-ad4f-acce72b12df7
SELECT e.*
FROM workspace.silver.Encounter e
LEFT ANTI JOIN workspace.silver.Provider p
    ON e.ProviderNPI = p.NPI;

-- 039 | 2026-12-02T17:20:43.495+00:00 | FINISHED | 2e4b6858-9773-4411-8626-da45935806f9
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

-- 040 | 2026-12-02T17:21:13.288+00:00 | FINISHED | 32a39c62-2530-4d64-8c71-492d513f10d4
CREATE OR REPLACE TABLE workspace.silver.Organization
USING DELTA
AS
WITH Organizations AS
(
    SELECT e.resource AS r
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Organization'
)
SELECT
    r.id AS OrganizationID,
    r.name AS OrganizationName,

    GET_JSON_OBJECT(r.type, '$[0].coding[0].code')
        AS OrganizationTypeCode,

    GET_JSON_OBJECT(r.type, '$[0].text')
        AS OrganizationType,

    r.active AS IsActive,

    GET_JSON_OBJECT(r.address, '$[0].line[0]') AS Address,
    GET_JSON_OBJECT(r.address, '$[0].city') AS City,
    GET_JSON_OBJECT(r.address, '$[0].state') AS State,
    GET_JSON_OBJECT(r.address, '$[0].postalCode') AS ZipCode,
    GET_JSON_OBJECT(r.address, '$[0].country') AS Country,

    TRY_ELEMENT_AT(
        FILTER(r.telecom, x -> x.system = 'phone'),
        1
    ).value AS Phone

FROM Organizations;

-- 041 | 2026-12-02T17:21:31.415+00:00 | FINISHED | b0f4f198-48c2-48f8-bb1e-8c6fb99569dd
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT OrganizationID) AS UniqueIDs
FROM workspace.silver.Organization;

-- 042 | 2026-12-02T17:21:49.580+00:00 | FINISHED | 07ca072b-ba71-49dc-89d8-0bca6beb3538
SELECT e.*
FROM workspace.silver.Encounter e
LEFT ANTI JOIN workspace.silver.Organization o
    ON e.OrganizationID = o.OrganizationID;

-- 043 | 2026-12-02T17:22:35.284+00:00 | FINISHED | 7f8d0c58-6870-4f31-baad-bc4b2ef851b9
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

-- 044 | 2026-12-02T17:23:05.985+00:00 | FINISHED | e1f51aac-4986-43fa-9349-3ebeccc202fa
CREATE OR REPLACE TABLE workspace.silver.Location
USING DELTA
AS
WITH Locations AS
(
    SELECT e.resource AS r
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Location'
)
SELECT
    r.id AS LocationID,
    r.name AS LocationName,

    GET_JSON_OBJECT(
        r.managingOrganization, '$.identifier.value'
    ) AS OrganizationID,

    r.status AS Status,

    GET_JSON_OBJECT(r.address, '$.line[0]') AS Address,
    GET_JSON_OBJECT(r.address, '$.city') AS City,
    GET_JSON_OBJECT(r.address, '$.state') AS State,
    GET_JSON_OBJECT(r.address, '$.postalCode') AS ZipCode,
    GET_JSON_OBJECT(r.address, '$.country') AS Country,

    TRY_ELEMENT_AT(
        FILTER(r.telecom, x -> x.system = 'phone'),
        1
    ).value AS Phone,

    TRY_CAST(r.position.latitude AS DOUBLE) AS Latitude,
    TRY_CAST(r.position.longitude AS DOUBLE) AS Longitude

FROM Locations;

-- 045 | 2026-12-02T17:23:17.372+00:00 | FINISHED | 85dec477-55e8-40bc-80af-b2428fd25a27
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT LocationID) AS UniqueIDs
FROM workspace.silver.Location;

-- 046 | 2026-12-02T17:23:33.540+00:00 | FINISHED | 4a09d6da-ef49-454c-969c-21956d7eb2c8
SELECT l.*
FROM workspace.silver.Location l
LEFT ANTI JOIN workspace.silver.Organization o
    ON l.OrganizationID = o.OrganizationID;

-- 047 | 2026-12-02T17:24:13.444+00:00 | FINISHED | 7362a0b2-6477-43ae-90aa-a774e2aa9bad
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

-- 048 | 2026-12-02T17:25:57.666+00:00 | FINISHED | 2bb921e8-ec1a-4fd6-93e9-fec6a8170717
CREATE OR REPLACE TABLE workspace.silver.Location
USING DELTA
AS
WITH Locations AS
(
    SELECT e.resource AS r
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Location'
)
SELECT
    r.id AS LocationID,
    COALESCE(r.name, r.description) AS LocationName,
    r.description AS LocationDescription,
    r.mode AS LocationMode,

    TRY_ELEMENT_AT(r.physicalType.coding, 1).code 
        AS PhysicalTypeCode,

    TRY_ELEMENT_AT(r.physicalType.coding, 1).display 
        AS PhysicalTypeName,

    GET_JSON_OBJECT(
        r.managingOrganization, '$.identifier.value'
    ) AS OrganizationID,

    r.status AS Status,

    GET_JSON_OBJECT(r.address, '$.line[0]') AS Address,
    GET_JSON_OBJECT(r.address, '$.city') AS City,
    GET_JSON_OBJECT(r.address, '$.state') AS State,
    GET_JSON_OBJECT(r.address, '$.postalCode') AS ZipCode,
    GET_JSON_OBJECT(r.address, '$.country') AS Country,

    TRY_ELEMENT_AT(
        FILTER(r.telecom, x -> x.system = 'phone'),
        1
    ).value AS Phone,

    TRY_CAST(r.position.latitude AS DOUBLE) AS Latitude,
    TRY_CAST(r.position.longitude AS DOUBLE) AS Longitude

FROM Locations;

-- 049 | 2026-12-02T17:26:25.089+00:00 | FINISHED | ba215351-45ad-4aeb-9020-c66ce44ecd65
SELECT *
FROM workspace.silver.Location
WHERE LocationID = 'bb1ad573-19b8-9cd8-68fb-0e6f684df992';

-- 050 | 2026-12-02T17:26:48.064+00:00 | FINISHED | f99e3b5a-b2f9-42c0-adb0-b37c715244c7
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT LocationID) AS UniqueIDs
FROM workspace.silver.Location;

-- 051 | 2026-12-02T17:27:05.678+00:00 | FINISHED | ef5ef5f2-e436-459a-b4df-5c15ae4eadf4
SELECT l.*
FROM workspace.silver.Location l
LEFT ANTI JOIN workspace.silver.Organization o
    ON l.OrganizationID = o.OrganizationID
WHERE l.OrganizationID IS NOT NULL;

-- 052 | 2026-12-02T17:28:35.217+00:00 | FINISHED | 3f576c31-1a4d-4d5c-bdd9-be58e7970d2b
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

-- 053 | 2026-12-02T17:29:51.733+00:00 | FINISHED | 5849d190-7173-4dec-9181-e156a783e841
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
        AS AbatementDateTime

FROM Conditions;

-- 054 | 2026-12-02T17:30:37.066+00:00 | FINISHED | efac26b3-3aed-4ac4-bb3a-50f0e3373ecb
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ConditionID) AS UniqueIDs
FROM workspace.silver.Condition;

-- 055 | 2026-12-02T17:31:01.291+00:00 | FINISHED | c8be11a5-e012-4ef9-8aec-a4e4ca4b1eed
SELECT c.*
FROM workspace.silver.Condition c
LEFT ANTI JOIN workspace.silver.Patient p
    ON c.PatientID = p.PatientID;

-- 056 | 2026-12-02T17:31:28.710+00:00 | FINISHED | bb15ed9a-d88c-432e-ae2a-11eecf090be4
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

-- 057 | 2026-12-02T17:32:10.379+00:00 | FINISHED | 4e514e7b-5986-4ecb-821d-019f390772c8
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

-- 058 | 2026-12-02T17:32:47.555+00:00 | FINISHED | cecdfa91-cdc5-4d24-931f-21c66f8338a6
CREATE OR REPLACE TABLE workspace.silver.Procedure
USING DELTA
AS
WITH Procedures AS
(
    SELECT e.resource AS r
    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Procedure'
)
SELECT
    r.id AS ProcedureID,

    REGEXP_REPLACE(
        r.subject.reference, '^urn:uuid:', ''
    ) AS PatientID,

    REGEXP_REPLACE(
        r.encounter.reference, '^urn:uuid:', ''
    ) AS EncounterID,

    NULLIF(
        SUBSTRING_INDEX(
            GET_JSON_OBJECT(r.location, '$.reference'),
            '|', -1
        ), ''
    ) AS LocationID,

    GET_JSON_OBJECT(r.location, '$.display')
        AS LocationName,

    GET_JSON_OBJECT(r.code, '$.coding[0].code')
        AS ProcedureCode,

    GET_JSON_OBJECT(r.code, '$.coding[0].system')
        AS CodingSystem,

    COALESCE(
        GET_JSON_OBJECT(r.code, '$.text'),
        GET_JSON_OBJECT(r.code, '$.coding[0].display')
    ) AS ProcedureName,

    r.status AS Status,

    TRY_CAST(r.performedPeriod.start AS TIMESTAMP)
        AS StartDateTime,

    TRY_CAST(r.performedPeriod.end AS TIMESTAMP)
        AS EndDateTime,

    TIMESTAMPDIFF(
        MINUTE,
        TRY_CAST(r.performedPeriod.start AS TIMESTAMP),
        TRY_CAST(r.performedPeriod.end AS TIMESTAMP)
    ) AS DurationMinutes

FROM Procedures;

-- 059 | 2026-12-02T17:33:00.255+00:00 | FINISHED | c1327a9a-8edd-483f-9065-372efcdd11d0
describe detail `silver`.`procedure`;

-- 060 | 2026-12-02T17:33:18.079+00:00 | FINISHED | 7cd13729-21f0-493d-a4a3-ffb635d66fa9
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ProcedureID) AS UniqueIDs
FROM workspace.silver.Procedure;

-- 061 | 2026-12-02T17:33:55.661+00:00 | FINISHED | 5af3395f-14ac-44aa-bad2-9c28b4a54ba0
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

-- 062 | 2026-12-02T17:34:31.058+00:00 | FINISHED | 2d34503f-2a45-43cd-b26a-eea23fc8bf02
SELECT
  *
FROM workspace.silver.Procedure pr;

-- 063 | 2026-12-02T17:35:01.681+00:00 | FINISHED | d3903d2a-95c3-4c79-a526-532a13e317bf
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

-- 064 | 2026-12-02T17:35:50.984+00:00 | FINISHED | 0d61439a-74a6-4f75-a40b-963c6b33027f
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

-- 065 | 2026-12-02T17:37:10.674+00:00 | FINISHED | a752c8a7-a452-4b7b-b152-04293ee773b6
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

-- 066 | 2026-12-02T17:38:12.575+00:00 | FINISHED | e41bb137-e7b0-4527-9dbd-d47de7247868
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
        AS HasComponents

FROM Observations;

-- 067 | 2026-12-02T17:38:23.226+00:00 | FINISHED | 636b1e96-d7bd-4fb4-9f06-053e8f63eb25
describe detail `silver`.`procedure`;

-- 068 | 2026-12-02T17:38:40.176+00:00 | FINISHED | fc1a537f-0743-443d-a897-820a8227cdf3
describe detail `silver`.`observation`;

-- 069 | 2026-12-02T17:38:51.081+00:00 | FINISHED | 42b1ee98-be78-40eb-96c1-0f653239e86e
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ObservationID) AS UniqueIDs
FROM workspace.silver.observation;

-- 070 | 2026-12-02T17:39:48.435+00:00 | FINISHED | bff108cd-63e4-469c-b69f-84c713c0cc34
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

-- 071 | 2026-12-02T17:40:43.775+00:00 | FINISHED | 10d3fad2-d90b-4b7c-bfb3-4dec227cc4a7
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
    ) AS CodedValueDescription

FROM Observations
LATERAL VIEW POSEXPLODE(r.component) AS pos, c;

-- 072 | 2026-12-02T17:40:56.828+00:00 | FINISHED | 0d560235-8faf-4a65-a694-3293a0d409e1
describe detail `silver`.`observationcomponent`;

-- 073 | 2026-12-02T17:41:03.431+00:00 | FINISHED | be80b206-92b2-4805-9252-f712da32313c
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ObservationID) AS UniqueIDs
FROM workspace.silver.observationcomponent;

-- 074 | 2026-12-02T17:41:33.935+00:00 | FINISHED | 0b1f4a7d-dc00-4a42-8289-4b9a626dff5d
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ObservationID, ComponentSequence)
        AS UniqueCompositeKeys
FROM workspace.silver.ObservationComponent;

-- 075 | 2026-12-02T17:42:02.194+00:00 | FINISHED | 05224ae5-a884-4a56-ae5b-44900920fdf8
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

-- 076 | 2026-12-02T18:33:46.756+00:00 | FINISHED | d41c35ea-8922-4707-8738-88855a6c13b6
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

-- 077 | 2026-12-02T18:34:19.730+00:00 | FINISHED | 9049c3c9-998b-461d-8261-a956da21b3fc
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

-- 078 | 2026-12-02T18:35:14.608+00:00 | FINISHED | 50890d4e-27a9-4265-9378-f9cbbc6f1cab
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

-- 079 | 2026-12-02T18:36:07.521+00:00 | FINISHED | 6aab1d20-b72d-4531-9b1f-fcd1dc9fa7f5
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
        ) AS MedicationCoding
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

    MedicationCoding.code AS MedicationCode,
    MedicationCoding.system AS CodingSystem,

    COALESCE(
        r.medicationCodeableConcept.text,
        MedicationCoding.display
    ) AS MedicationName,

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
    Dosage.timing.repeat.periodUnit AS PeriodUnit

FROM MedicationDetails;

-- 080 | 2026-12-02T18:36:31.670+00:00 | FINISHED | daa782df-38b9-4c98-b02e-dfe4af5ec268
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT MedicationRequestID) AS UniqueIDs
FROM workspace.silver.MedicationRequest;

-- 081 | 2026-12-02T18:37:14.814+00:00 | FINISHED | 3947ef55-9952-45db-9bbe-3f19cbead25e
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

-- 082 | 2026-12-02T18:38:39.374+00:00 | FINISHED | fd450fce-fbd4-4fc7-ae4b-e1f7de28428b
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

-- 083 | 2026-12-02T18:39:23.701+00:00 | FINISHED | 15424bd3-922e-473c-b2b8-a94ada5e66ee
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

-- 084 | 2026-12-02T18:40:09.842+00:00 | FINISHED | 551782ac-f706-4c7d-8606-6f1be443539e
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

-- 085 | 2026-12-02T18:40:53.573+00:00 | FINISHED | f3d6daa8-6aa1-42d3-a5aa-04c860c271a5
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

-- 086 | 2026-12-02T18:41:10.874+00:00 | FINISHED | 5a154e91-14a9-44ca-919d-387cef30fb9b
self._target(*self._args, **self._kwargs);

-- 087 | 2026-12-02T18:41:22.287+00:00 | FINISHED | d2b16ce2-443b-410a-a051-301456f6cb41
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

    r.status AS Status

FROM Medications;

-- 088 | 2026-12-02T18:41:31.572+00:00 | FINISHED | e590e0f3-121c-4a61-a17e-fde63605cd7a
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT MedicationID) AS UniqueIDs,
    COUNT(DISTINCT MedicationCode) AS UniqueMedicationCodes
FROM workspace.silver.Medication;

-- 089 | 2026-12-02T18:42:01.776+00:00 | FINISHED | 10de172a-a07e-4477-a65f-a90e45d93ead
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

-- 090 | 2026-12-02T18:42:51.016+00:00 | FINISHED | 757f01f1-4e82-44db-9d30-446affec23ab
CREATE OR REPLACE TABLE workspace.silver.MedicationMaster
USING DELTA
AS
WITH CombinedMedications AS
(
    SELECT
        CodingSystem,
        MedicationCode,
        MedicationName,
        'Medication' AS Source,
        1 AS SourcePriority
    FROM workspace.silver.Medication

    UNION ALL

    SELECT
        CodingSystem,
        MedicationCode,
        MedicationName,
        'MedicationRequest' AS Source,
        2 AS SourcePriority
    FROM workspace.silver.MedicationRequest
),
RankedMedications AS
(
    SELECT
        *,
        ROW_NUMBER() OVER
        (
            PARTITION BY CodingSystem, MedicationCode
            ORDER BY
                CASE WHEN MedicationName IS NULL THEN 1 ELSE 0 END,
                SourcePriority,
                MedicationName
        ) AS RN
    FROM CombinedMedications
    WHERE MedicationCode IS NOT NULL
      AND CodingSystem IS NOT NULL
)
SELECT
    CodingSystem,
    MedicationCode,
    MedicationName,
    Source AS PreferredSource
FROM RankedMedications
WHERE RN = 1;

-- 091 | 2026-12-02T18:43:13.630+00:00 | FINISHED | dc637df1-6230-4fe2-b13f-c5b11d40fb43
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT CodingSystem, MedicationCode)
        AS UniqueKeys
FROM workspace.silver.MedicationMaster;

-- 092 | 2026-12-02T18:43:39.172+00:00 | FINISHED | 9057ee1b-200b-4463-aab2-af121cf5081a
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

-- 093 | 2026-12-02T18:44:16.192+00:00 | FINISHED | f4f758e1-90c8-4049-8216-6392dbce9ae6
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

-- 094 | 2026-12-02T18:44:47.055+00:00 | FINISHED | bbc1377e-51c1-40c2-884b-ed998753498f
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

-- 095 | 2026-12-02T18:45:37.511+00:00 | FINISHED | 0dd60c70-a335-4905-be73-197e2e1b5b49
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
    Dosage.timing.repeat.periodUnit AS PeriodUnit

FROM MedicationDetails d
LEFT JOIN workspace.silver.Medication m
    ON d.MedicationID = m.MedicationID;

-- 096 | 2026-12-02T18:46:02.623+00:00 | FINISHED | 18685853-757e-4ccb-bcb0-ca62c70a8f4f
SELECT
    MedicationSource,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT MedicationRequestID) AS UniqueIDs,
    COUNT(MedicationCode) AS PopulatedCodes
FROM workspace.silver.MedicationRequest
GROUP BY MedicationSource;

-- 097 | 2026-12-02T18:46:29.017+00:00 | FINISHED | e44d5dbd-2076-4b31-95e2-4a0246a60ff8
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

-- 098 | 2026-12-02T18:47:16.299+00:00 | FINISHED | 916d804c-e274-4971-befa-b17838efa2ad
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

-- 099 | 2026-12-02T18:48:00.529+00:00 | FINISHED | 3ab541ba-b6fb-48df-8b65-ff52dba753fc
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

-- 100 | 2026-12-02T18:50:59.018+00:00 | FINISHED | 7595e557-99c6-40de-860f-7e7653b216b2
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

-- 101 | 2026-12-02T18:51:33.102+00:00 | FINISHED | 74e23a91-3ef4-47de-8c1e-c98de23cb9cd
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
    ) AS DoseUnitSystem

FROM AdministrationDetails;

-- 102 | 2026-12-02T18:51:46.353+00:00 | FINISHED | 8826df2f-cf5d-4806-b238-00154e028a42
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT MedicationAdministrationID) AS UniqueIDs,
    COUNT(MedicationCode) AS PopulatedMedicationCodes,
    COUNT(AdministrationDateTime) AS PopulatedDates,
    COUNT(DoseQuantity) AS PopulatedDosages,
    COUNT(DoseUnit) AS PopulatedDoseUnits
FROM workspace.silver.MedicationAdministration;

-- 103 | 2026-12-02T18:52:21.408+00:00 | FINISHED | d85bd401-0391-4da4-8c9c-60a361dffb6f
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

-- 104 | 2026-12-02T18:53:35.218+00:00 | FINISHED | 940bf1df-ff1c-4dea-a1a7-47adb6ad8f8d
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

-- 105 | 2026-12-02T18:56:39.752+00:00 | FINISHED | 2b021262-6d91-457e-97ca-0e300414a7f6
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

-- 106 | 2026-12-02T18:58:55.849+00:00 | FINISHED | 001c0ab6-bbe6-4c38-80f0-0995bcec7577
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

-- 107 | 2026-12-02T18:59:57.696+00:00 | FINISHED | a3236eaf-0987-48ab-b3eb-c5910902d0e0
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
    ) AS Currency

FROM Claims;

-- 108 | 2026-12-02T19:00:23.114+00:00 | FINISHED | 2e2ee8e1-520d-403f-9347-04cd1696f850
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

-- 109 | 2026-12-02T19:00:52.515+00:00 | FINISHED | 23d19b60-0506-48f0-a814-7eaa87af7536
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

-- 110 | 2026-12-02T19:02:25.185+00:00 | FINISHED | 10cd5825-938c-434f-97a8-fc6c30b016d5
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

-- 111 | 2026-12-02T19:03:02.139+00:00 | FINISHED | a3051a99-b3c5-4fe8-ad8b-6cddf3ad4f61
CREATE OR REPLACE TABLE workspace.silver.ClaimItem
USING DELTA
AS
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
    ClaimID,

    TRY_CAST(
        GET_JSON_OBJECT(ItemJson, '$.sequence')
        AS INT
    ) AS ItemSequence,

    REGEXP_REPLACE(
        GET_JSON_OBJECT(ItemJson, '$.encounter[0].reference'),
        '^urn:uuid:', ''
    ) AS EncounterID,

    TRY_CAST(
        GET_JSON_OBJECT(ItemJson, '$.diagnosisSequence[0]')
        AS INT
    ) AS DiagnosisSequence,

    TRY_CAST(
        GET_JSON_OBJECT(ItemJson, '$.procedureSequence[0]')
        AS INT
    ) AS ProcedureSequence,

    TRY_CAST(
        GET_JSON_OBJECT(ItemJson, '$.informationSequence[0]')
        AS INT
    ) AS InformationSequence,

    GET_JSON_OBJECT(
        ItemJson, '$.productOrService.coding[0].code'
    ) AS ServiceCode,

    GET_JSON_OBJECT(
        ItemJson, '$.productOrService.coding[0].system'
    ) AS CodingSystem,

    COALESCE(
        GET_JSON_OBJECT(ItemJson, '$.productOrService.text'),
        GET_JSON_OBJECT(ItemJson, '$.productOrService.coding[0].display')
    ) AS ServiceDescription,

    TRY_CAST(
        GET_JSON_OBJECT(ItemJson, '$.net.value')
        AS DECIMAL(18,2)
    ) AS NetAmount,

    GET_JSON_OBJECT(
        ItemJson, '$.net.currency'
    ) AS Currency

FROM ClaimItems;

-- 112 | 2026-12-02T19:03:12.635+00:00 | FINISHED | 29d6dabd-3bac-447b-a8cc-3c2c08d6c670
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ClaimID, ItemSequence) AS UniqueKeys,
    COUNT(DISTINCT ClaimID) AS UniqueClaims,
    COUNT(NetAmount) AS PopulatedAmounts,
    COUNT(*) - COUNT(NetAmount) AS MissingAmounts
FROM workspace.silver.ClaimItem;

-- 113 | 2026-12-02T19:03:45.375+00:00 | FINISHED | 97879d72-0ddd-40e2-b048-b437fccf7d34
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

-- 114 | 2026-12-02T19:04:24.559+00:00 | FINISHED | 38e9c212-437b-41e3-91a2-85e155bb3be0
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

-- 115 | 2026-12-02T19:05:17.927+00:00 | FINISHED | a9355421-2eba-4cec-a8b8-0873d2e8823f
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

-- 116 | 2026-12-02T19:06:01.786+00:00 | FINISHED | efa9d9e9-3e1f-48f0-b02c-8218a6e7a4d9
ALTER TABLE workspace.silver.Claim
ADD COLUMNS (MedicationRequestID STRING);

-- 117 | 2026-12-02T19:06:28.497+00:00 | FINISHED | 356e0e63-a3b1-4467-b379-c674a6adf9a9
MERGE INTO workspace.silver.Claim AS Target
USING
(
    SELECT
        e.resource.id AS ClaimID,

        REGEXP_REPLACE(
            GET_JSON_OBJECT(
                TO_JSON(e.resource),
                '$.prescription.reference'
            ),
            '^urn:uuid:', ''
        ) AS MedicationRequestID

    FROM read_files(
        '/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/',
        format => 'json',
        multiLine => true
    )
    LATERAL VIEW EXPLODE(entry) AS e
    WHERE e.resource.resourceType = 'Claim'

) AS Source
ON Target.ClaimID = Source.ClaimID

WHEN MATCHED THEN
    UPDATE SET
        Target.MedicationRequestID = Source.MedicationRequestID;

-- 118 | 2026-12-02T19:06:56.300+00:00 | FINISHED | fd6f817b-cacc-4978-a342-1bd9d51fc357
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

-- 119 | 2026-12-02T19:08:45.494+00:00 | FINISHED | 73095b3d-97aa-4d8e-a9ef-132c57f01028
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

-- 120 | 2026-12-02T19:09:19.029+00:00 | FINISHED | 709293e2-ac2d-4571-9816-d82fe47db87a
CREATE OR REPLACE TABLE workspace.silver.ClaimDiagnosis
USING DELTA
AS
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
ClaimDiagnoses AS
(
    SELECT
        GET_JSON_OBJECT(RawJson, '$.id') AS ClaimID,
        DiagnosisJson
    FROM Claims
    LATERAL VIEW EXPLODE(
        FROM_JSON(
            GET_JSON_OBJECT(RawJson, '$.diagnosis'),
            'ARRAY<STRING>'
        )
    ) AS DiagnosisJson
)
SELECT
    ClaimID,

    TRY_CAST(
        GET_JSON_OBJECT(DiagnosisJson, '$.sequence')
        AS INT
    ) AS DiagnosisSequence,

    REGEXP_REPLACE(
        GET_JSON_OBJECT(
            DiagnosisJson,
            '$.diagnosisReference.reference'
        ),
        '^urn:uuid:', ''
    ) AS ConditionID

FROM ClaimDiagnoses;

-- 121 | 2026-12-02T19:09:32.373+00:00 | FINISHED | 1ebd8af0-72e2-4ee2-969c-32a3182b366a
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ClaimID, DiagnosisSequence) AS UniqueKeys,
    COUNT(DISTINCT ClaimID) AS UniqueClaims,
    COUNT(ConditionID) AS PopulatedConditions,
    COUNT(DISTINCT ConditionID) AS UniqueConditions
FROM workspace.silver.ClaimDiagnosis;

-- 122 | 2026-12-02T19:10:05.629+00:00 | FINISHED | 18d1b38f-ecff-4ad2-a43d-dadaa298b429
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

-- 123 | 2026-12-02T19:10:42.110+00:00 | FINISHED | b3ce55ed-d2c2-4b76-a223-acf11dbc48f7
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

-- 124 | 2026-12-02T19:11:17.322+00:00 | FINISHED | 3afa7585-338a-4b80-9dbd-28ff46ddca5b
CREATE OR REPLACE TABLE workspace.silver.ClaimProcedure
USING DELTA
AS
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
ClaimProcedures AS
(
    SELECT
        GET_JSON_OBJECT(RawJson, '$.id') AS ClaimID,
        ProcedureJson
    FROM Claims
    LATERAL VIEW EXPLODE(
        FROM_JSON(
            GET_JSON_OBJECT(RawJson, '$.procedure'),
            'ARRAY<STRING>'
        )
    ) AS ProcedureJson
)
SELECT
    ClaimID,

    TRY_CAST(
        GET_JSON_OBJECT(ProcedureJson, '$.sequence')
        AS INT
    ) AS ProcedureSequence,

    REGEXP_REPLACE(
        GET_JSON_OBJECT(
            ProcedureJson,
            '$.procedureReference.reference'
        ),
        '^urn:uuid:', ''
    ) AS ProcedureID

FROM ClaimProcedures;

-- 125 | 2026-12-02T19:11:29.365+00:00 | FINISHED | 6b30f391-fdb5-469a-9bd0-ae2844cff8c0
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ClaimID, ProcedureSequence) AS UniqueKeys,
    COUNT(DISTINCT ClaimID) AS UniqueClaims,
    COUNT(ProcedureID) AS PopulatedProcedures,
    COUNT(DISTINCT ProcedureID) AS UniqueProcedures
FROM workspace.silver.ClaimProcedure;

-- 126 | 2026-12-02T19:11:48.551+00:00 | FINISHED | 5988cd54-de99-438b-ad2d-6667d18c1b62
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

-- 127 | 2026-12-02T19:12:17.828+00:00 | FINISHED | be400149-517e-4eb2-877e-c2caf521bd7e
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

-- 128 | 2026-12-02T19:13:53.333+00:00 | FINISHED | 5a169950-738d-4c13-a9d7-a5f18d72acaf
CREATE OR REPLACE TABLE workspace.silver.ClaimSupportingInfo
USING DELTA
AS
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
SupportingInfo AS
(
    SELECT
        GET_JSON_OBJECT(RawJson, '$.id') AS ClaimID,
        InfoJson
    FROM Claims
    LATERAL VIEW EXPLODE(
        FROM_JSON(
            GET_JSON_OBJECT(RawJson, '$.supportingInfo'),
            'ARRAY<STRING>'
        )
    ) AS InfoJson
)
SELECT
    ClaimID,

    TRY_CAST(
        GET_JSON_OBJECT(InfoJson, '$.sequence')
        AS INT
    ) AS InformationSequence,

    GET_JSON_OBJECT(
        InfoJson, '$.category.coding[0].code'
    ) AS CategoryCode,

    GET_JSON_OBJECT(
        InfoJson, '$.category.coding[0].system'
    ) AS CategoryCodingSystem,

    GET_JSON_OBJECT(
        InfoJson, '$.category.coding[0].display'
    ) AS CategoryDescription,

    InfoJson AS RawSupportingInfo

FROM SupportingInfo;

-- 129 | 2026-12-02T19:14:03.313+00:00 | FINISHED | 30ba3425-46a3-4c29-8ce3-354d141eab26
SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT ClaimID, InformationSequence) AS UniqueKeys,
    COUNT(DISTINCT ClaimID) AS UniqueClaims,
    COUNT(CategoryCode) AS PopulatedCategories,
    COUNT(DISTINCT CategoryCode) AS UniqueCategories,
    COUNT(DISTINCT CategoryCodingSystem) AS UniqueCodingSystems
FROM workspace.silver.ClaimSupportingInfo;

-- 130 | 2026-12-02T19:14:19.270+00:00 | FINISHED | c71295fd-f324-41ef-8419-ff5738865a96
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

-- 131 | 2026-12-02T19:14:41.490+00:00 | FINISHED | 67ec5d9e-d678-489d-b8c5-2051837a8e2f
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

-- 132 | 2026-12-02T19:14:52.675+00:00 | FINISHED | 780827ca-569c-4db6-a606-b2e6d47d9c2a
SELECT
    CategoryCode,
    CategoryCodingSystem,
    COUNT(*) AS RecordCount
FROM workspace.silver.ClaimSupportingInfo
GROUP BY
    CategoryCode,
    CategoryCodingSystem
ORDER BY RecordCount DESC;

-- 133 | 2026-12-02T19:15:58.944+00:00 | FINISHED | 3718927a-009f-4fec-8bbe-720d0e9cce76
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

-- 134 | 2026-12-02T19:16:58.782+00:00 | FINISHED | 19541de0-2624-4196-8227-d89a2a0bc1eb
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

-- 135 | 2026-12-02T19:18:44.388+00:00 | FINISHED | aeb1fb43-90af-431b-b1a9-e601c2325dba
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

-- 136 | 2026-12-02T19:19:41.751+00:00 | FINISHED | d7d8b173-fa43-4a5c-a48d-2a51b9e77d9f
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

-- 137 | 2026-12-02T19:20:18.631+00:00 | FINISHED | 1ed3c538-f518-47e7-ae6d-b0561bbfcf9e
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

-- 138 | 2026-12-02T19:21:04.834+00:00 | FINISHED | 16cfacb0-9dcb-4672-9617-49fb63dea069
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

-- 139 | 2026-12-02T19:23:12.945+00:00 | FINISHED | 11cf9835-e887-4c73-ada8-e3d261b2b850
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
    ) AS PaymentDate

FROM EOB;

-- 140 | 2026-12-02T19:23:26.497+00:00 | FINISHED | 57286f34-8716-4047-8a88-3595bff3a56f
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

-- 141 | 2026-12-02T19:23:43.478+00:00 | FINISHED | 570926f8-62ff-47f6-b465-471639d9abc6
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

-- 142 | 2026-12-02T19:24:22.138+00:00 | FINISHED | e0af2627-c980-45c1-a893-47b134e5196f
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
