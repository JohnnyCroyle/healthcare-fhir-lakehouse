-- Optional: not confirmed executed in original lab.
CREATE OR REPLACE TABLE workspace.bronze.fhir_bundles USING DELTA AS SELECT _metadata.file_path AS SourceFile, CURRENT_TIMESTAMP() AS IngestionDateTime, value AS RawJson FROM read_files('/Volumes/workspace/bronze/fhir_raw/synthea_sample_data_fhir_latest/', format => 'text', wholeText => true);
