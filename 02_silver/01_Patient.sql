-- Recovered successful query history; statement ID: efbc160d-21fe-42cd-a5c4-519400d49ee0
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
    ) AS Longitude,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(p), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted

FROM Patients;
