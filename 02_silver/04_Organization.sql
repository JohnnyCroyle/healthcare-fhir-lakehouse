-- Recovered successful query history; statement ID: 32a39c62-2530-4d64-8c71-492d513f10d4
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
    ).value AS Phone,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(r), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted    

FROM Organizations;
