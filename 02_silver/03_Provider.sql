-- Recovered successful query history; statement ID: 00b6d7dc-e624-4c4d-97df-22fc5237601e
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
    ).value AS Email,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(r), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted   

FROM Providers;
