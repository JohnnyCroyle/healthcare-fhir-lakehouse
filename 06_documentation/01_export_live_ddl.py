# Run in Databricks Python notebook. Read-only against tables.
import zipfile, io
names = ['Patient', 'Encounter', 'Provider', 'Organization', 'Location', 'Condition', 'Procedure', 'Observation', 'ObservationComponent', 'Medication', 'MedicationRequest', 'MedicationMaster', 'MedicationAdministration', 'Claim', 'ClaimItem', 'ClaimDiagnosis', 'ClaimProcedure', 'ClaimSupportingInfo', 'ExplanationOfBenefit', 'EOBItem', 'EOBItemAdjudication']

buf = io.BytesIO()
with zipfile.ZipFile(buf, 'w', zipfile.ZIP_DEFLATED) as z:
    for name in names:
        ddl = spark.sql(f"SHOW CREATE TABLE workspace.silver.{name}").first()[0]
        z.writestr(f"{name}.sql", ddl + ";\n")
        z.writestr(f"{name}_schema.json", spark.table(f"workspace.silver.{name}").schema.json())
output = "/Volumes/workspace/bronze/fhir_raw/silver_live_ddl.zip"
# Prefer a separate documentation volume so exports do not enter ingestion paths.
spark.sql("CREATE VOLUME IF NOT EXISTS workspace.silver.build_reference")
output = "/Volumes/workspace/silver/build_reference/silver_live_ddl.zip"
with open(output, "wb") as f:
    f.write(buf.getvalue())
print(output)
# SHOW CREATE TABLE preserves current DDL, not the original CTAS transformation.
