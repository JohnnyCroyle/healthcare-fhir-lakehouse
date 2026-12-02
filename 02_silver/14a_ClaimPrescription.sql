-- Run immediately after 14_Claim.sql; original successful schema evolution and backfill.
ALTER TABLE workspace.silver.Claim
ADD COLUMNS (MedicationRequestID STRING);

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
