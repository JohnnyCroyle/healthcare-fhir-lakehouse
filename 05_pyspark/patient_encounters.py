from pyspark.sql import functions as F


def get_patient_encounters(spark, start_date, end_date):

    patients = spark.table("workspace.silver.Patient").alias("P")
    encounters = spark.table("workspace.silver.Encounter").alias("E")

    result = (
        patients
        .join(
            encounters,
            F.col("P.PatientID") == F.col("E.PatientID"),
            "inner"
        )
        .filter(
            (F.col("E.StartDateTime") >= F.to_date(F.lit(start_date))) &
            (F.col("E.StartDateTime") < F.date_add(F.to_date(F.lit(end_date)), 1))
        )
        .select(
            "P.PatientID",
            "P.MRN",
            "P.FirstName",
            "P.LastName",
            "P.DateOfBirth",
            "P.Gender",
            "E.EncounterID",
            "E.EncounterClass",
            "E.EncounterType",
            F.col("E.StartDateTime").alias("AdmissionDateTime"),
            F.col("E.EndDateTime").alias("DischargeDateTime"),
            "E.ProviderName",
            "E.OrganizationName"
        )
        .orderBy(F.col("AdmissionDateTime").desc())
    )

    return result


def get_inpatient_encounters(spark, start_date, end_date):

    patients = spark.table("workspace.silver.Patient").alias("P")
    encounters = spark.table("workspace.silver.Encounter").alias("E")

    result = (
        patients
        .join(
            encounters,
            F.col("P.PatientID") == F.col("E.PatientID"),
            "inner"
        )
        .filter(
            (F.col("E.StartDateTime") >= F.to_date(F.lit(start_date))) &
            (F.col("E.StartDateTime") < F.date_add(F.to_date(F.lit(end_date)), 1)) &
            (F.col("E.EncounterClass") == "IMP")
        )
        .select(
            "P.PatientID",
            "P.MRN",
            "P.FirstName",
            "P.LastName",
            "P.DateOfBirth",
            "P.Gender",
            "E.EncounterID",
            "E.EncounterClass",
            "E.EncounterType",
            F.col("E.StartDateTime").alias("AdmissionDateTime"),
            F.col("E.EndDateTime").alias("DischargeDateTime"),
            "E.ProviderName",
            "E.OrganizationName"
        )
        .orderBy(F.col("AdmissionDateTime").desc())
    )

    return result



def get_emergency_encounters(spark, start_date, end_date):

    patients = spark.table("workspace.silver.Patient").alias("P")
    encounters = spark.table("workspace.silver.Encounter").alias("E")

    result = (
        patients
        .join(
            encounters,
            F.col("P.PatientID") == F.col("E.PatientID"),
            "inner"
        )
        .filter(
            (F.col("E.StartDateTime") >= F.to_date(F.lit(start_date))) &
            (F.col("E.StartDateTime") < F.date_add(F.to_date(F.lit(end_date)), 1)) &
            (F.col("E.EncounterClass") == "EMER")
        )
        .select(
            "P.PatientID",
            "P.MRN",
            "P.FirstName",
            "P.LastName",
            "P.DateOfBirth",
            "P.Gender",
            "E.EncounterID",
            "E.EncounterClass",
            "E.EncounterType",
            F.col("E.StartDateTime").alias("AdmissionDateTime"),
            F.col("E.EndDateTime").alias("DischargeDateTime"),
            "E.ProviderName",
            "E.OrganizationName"
        )
        .orderBy(F.col("AdmissionDateTime").desc())
    )

    return result



def get_encounters_by_class(spark, start_date, end_date, encounter_class):

    patients = spark.table("workspace.silver.Patient").alias("P")
    encounters = spark.table("workspace.silver.Encounter").alias("E")

    result = (
        patients
        .join(
            encounters,
            F.col("P.PatientID") == F.col("E.PatientID"),
            "inner"
        )
        .filter(
            (F.col("E.StartDateTime") >= F.to_date(F.lit(start_date))) &
            (F.col("E.StartDateTime") < F.date_add(F.to_date(F.lit(end_date)), 1)) &
            (F.col("E.EncounterClass") == encounter_class)
        )
        .select(
            "P.PatientID",
            "P.MRN",
            "P.FirstName",
            "P.LastName",
            "P.DateOfBirth",
            "P.Gender",
            "E.EncounterID",
            "E.EncounterClass",
            "E.EncounterType",
            F.col("E.StartDateTime").alias("AdmissionDateTime"),
            F.col("E.EndDateTime").alias("DischargeDateTime"),
            "E.ProviderName",
            "E.OrganizationName"
        )
        .orderBy(F.col("AdmissionDateTime").desc())
    )

    return result


