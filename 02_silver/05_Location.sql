-- Recovered successful query history; statement ID: 2bb921e8-ec1a-4fd6-93e9-fec6a8170717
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
    TRY_CAST(r.position.longitude AS DOUBLE) AS Longitude,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(r), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted    

FROM Locations;
