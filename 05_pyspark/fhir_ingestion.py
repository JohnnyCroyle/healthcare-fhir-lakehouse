from pyspark.sql import functions as F


def get_fhir_resources(spark, source_path, resource_type):

    raw = spark.read.text(source_path, wholetext=True)

    resources = (
        raw.select(
            F.explode(
                F.from_json(
                    F.get_json_object("value", "$.entry"),
                    "ARRAY<STRING>"
                )
            ).alias("EntryJson")
        )
        .select(
            F.get_json_object("EntryJson", "$.resource").alias("RawJson")
        )
        .filter(
            F.get_json_object("RawJson", "$.resourceType") == resource_type
        )
        .select(
            F.get_json_object("RawJson", "$.id").alias("ResourceID"),
            "RawJson"
        )
    )

    return resources



def transform_patients(resources):

    patients = (
        resources
        .withColumn(
            "Identifiers",
            F.from_json(
                F.get_json_object("RawJson", "$.identifier"),
                "ARRAY<STRUCT<system:STRING,value:STRING>>"
            )
        )
        .withColumn(
            "Extensions",
            F.from_json(
                F.get_json_object("RawJson", "$.extension"),
                """ARRAY<STRUCT<
                    url:STRING,
                    valueCode:STRING,
                    valueString:STRING,
                    valueAddress:STRUCT<
                        city:STRING,
                        state:STRING,
                        country:STRING
                    >,
                    extension:ARRAY<STRUCT<
                        url:STRING,
                        valueString:STRING
                    >>
                >>"""
            )
        )
        .withColumn(
            "Telecom",
            F.from_json(
                F.get_json_object("RawJson", "$.telecom"),
                "ARRAY<STRUCT<system:STRING,value:STRING>>"
            )
        )
    )

    result = patients.select(
        F.col("ResourceID").alias("PatientID"),

        F.expr("""
            TRY_ELEMENT_AT(
                FILTER(Identifiers, x ->
                    x.system = 'http://hospital.smarthealthit.org'), 1
            ).value
        """).alias("MRN"),

        F.get_json_object("RawJson", "$.name[0].prefix[0]").alias("Prefix"),
        F.get_json_object("RawJson", "$.name[0].given[0]").alias("FirstName"),
        F.get_json_object("RawJson", "$.name[0].given[1]").alias("MiddleName"),
        F.get_json_object("RawJson", "$.name[0].family").alias("LastName"),

        F.expr("""
            TRY_CAST(
                GET_JSON_OBJECT(RawJson, '$.birthDate') AS DATE
            )
        """).alias("DateOfBirth"),

        F.get_json_object("RawJson", "$.gender").alias("Gender"),

        F.expr("""
            TRY_ELEMENT_AT(
                FILTER(Extensions, x ->
                    x.url LIKE '%us-core-birthsex'), 1
            ).valueCode
        """).alias("BirthSex"),

        F.get_json_object("RawJson", "$.maritalStatus.text").alias("MaritalStatus"),

        F.expr("""
            TRY_ELEMENT_AT(
                FILTER(
                    TRY_ELEMENT_AT(
                        FILTER(Extensions, x ->
                            x.url LIKE '%us-core-race'), 1
                    ).extension,
                    x -> x.url = 'text'
                ), 1
            ).valueString
        """).alias("Race"),

        F.expr("""
            TRY_ELEMENT_AT(
                FILTER(
                    TRY_ELEMENT_AT(
                        FILTER(Extensions, x ->
                            x.url LIKE '%us-core-ethnicity'), 1
                    ).extension,
                    x -> x.url = 'text'
                ), 1
            ).valueString
        """).alias("Ethnicity"),

        F.get_json_object("RawJson", "$.communication[0].language.text").alias("Language"),

        F.get_json_object("RawJson", "$.address[0].line[0]").alias("Address"),
        F.get_json_object("RawJson", "$.address[0].city").alias("City"),
        F.get_json_object("RawJson", "$.address[0].state").alias("State"),
        F.get_json_object("RawJson", "$.address[0].postalCode").alias("ZipCode"),
        F.get_json_object("RawJson", "$.address[0].country").alias("Country"),

        F.expr("""
            TRY_ELEMENT_AT(
                FILTER(Telecom, x -> x.system = 'phone'), 1
            ).value
        """).alias("Phone"),

        F.expr("""
            TRY_ELEMENT_AT(
                FILTER(Extensions, x ->
                    x.url LIKE '%patient-birthPlace'), 1
            ).valueAddress.city
        """).alias("BirthCity"),

        F.expr("""
            TRY_ELEMENT_AT(
                FILTER(Extensions, x ->
                    x.url LIKE '%patient-birthPlace'), 1
            ).valueAddress.state
        """).alias("BirthState"),

        F.expr("""
            TRY_ELEMENT_AT(
                FILTER(Extensions, x ->
                    x.url LIKE '%patient-birthPlace'), 1
            ).valueAddress.country
        """).alias("BirthCountry"),

        F.expr("""
            TRY_ELEMENT_AT(
                FILTER(Extensions, x ->
                    x.url LIKE '%patient-mothersMaidenName'), 1
            ).valueString
        """).alias("MothersMaidenName"),

        F.get_json_object(
            "RawJson", "$.multipleBirthBoolean"
        ).cast("boolean").alias("MultipleBirth"),

        F.expr("""
            TRY_CAST(
                GET_JSON_OBJECT(
                    RawJson,
                    '$.address[0].extension[0].extension[0].valueDecimal'
                ) AS DOUBLE
            )
        """).alias("Latitude"),

        F.expr("""
            TRY_CAST(
                GET_JSON_OBJECT(
                    RawJson,
                    '$.address[0].extension[0].extension[1].valueDecimal'
                ) AS DOUBLE
            )
        """).alias("Longitude")
    )

    return result


def standardize_state(spark, dataframe):

    mapping = spark.table("workspace.reference.StateMapping")

    result = (
        dataframe.alias("P")
        .join(
            mapping.alias("M"),
            (F.col("P.State") == F.col("M.SourceValue")) &
            (F.col("P.Country") == F.col("M.CountryCode")),
            "left"
        )
        .select(
            "P.*",
            F.col("M.StandardValue").alias("MappedState")
        )
        .withColumn(
            "State",
            F.coalesce(F.col("MappedState"), F.col("State"))
        )
        .drop("MappedState")
    )

    return result


def standardize_marital_status(spark, dataframe, resources):

    codes = resources.select(
        F.col("ResourceID").alias("PatientID"),
        F.get_json_object(
            "RawJson", "$.maritalStatus.coding[0].system"
        ).alias("CodingSystem"),
        F.get_json_object(
            "RawJson", "$.maritalStatus.coding[0].code"
        ).alias("Code")
    )

    mapping = spark.table(
        "workspace.reference.MaritalStatusMapping"
    )

    lookup = (
        codes.alias("C")
        .join(
            mapping.alias("M"),
            (F.col("C.CodingSystem") == F.col("M.CodingSystem")) &
            (F.col("C.Code") == F.col("M.Code")),
            "left"
        )
        .select(
            F.col("C.PatientID"),
            F.col("M.StandardValue").alias("MappedMaritalStatus")
        )
    )

    result = (
        dataframe.join(lookup, "PatientID", "left")
        .withColumn(
            "MaritalStatus",
            F.coalesce(
                F.col("MappedMaritalStatus"),
                F.col("MaritalStatus")
            )
        )
        .drop("MappedMaritalStatus")
    )

    return result



def standardize_zip_code(dataframe):

    result = dataframe.withColumn(
        "ZipCode",
        F.when(
            (F.col("Country") == "US") &
            (F.col("ZipCode") == "00000"),
            F.lit(None).cast("string")
        ).otherwise(F.col("ZipCode"))
    )

    return result




def standardize_language(spark, dataframe, resources):

    codes = resources.select(
        F.col("ResourceID").alias("PatientID"),
        F.get_json_object(
            "RawJson",
            "$.communication[0].language.coding[0].system"
        ).alias("CodingSystem"),
        F.get_json_object(
            "RawJson",
            "$.communication[0].language.coding[0].code"
        ).alias("Code")
    )

    mapping = spark.table(
        "workspace.reference.LanguageMapping"
    )

    lookup = (
        codes.alias("C")
        .join(
            mapping.alias("M"),
            (F.col("C.CodingSystem") == F.col("M.CodingSystem")) &
            (F.col("C.Code") == F.col("M.Code")),
            "left"
        )
        .select(
            F.col("C.PatientID"),
            F.col("M.StandardValue").alias("MappedLanguage")
        )
    )

    result = (
        dataframe.join(lookup, "PatientID", "left")
        .withColumn(
            "Language",
            F.coalesce(
                F.col("MappedLanguage"),
                F.col("Language")
            )
        )
        .drop("MappedLanguage")
    )

    return result            