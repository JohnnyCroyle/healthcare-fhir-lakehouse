SELECT 'Patient' AS TableName, 112 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT PatientID) AS UniqueKeys FROM workspace.silver.Patient
UNION ALL
SELECT 'Encounter' AS TableName, 7548 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT EncounterID) AS UniqueKeys FROM workspace.silver.Encounter
UNION ALL
SELECT 'Provider' AS TableName, 280 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT ProviderID) AS UniqueKeys FROM workspace.silver.Provider
UNION ALL
SELECT 'Organization' AS TableName, 280 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT OrganizationID) AS UniqueKeys FROM workspace.silver.Organization
UNION ALL
SELECT 'Location' AS TableName, 281 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT LocationID) AS UniqueKeys FROM workspace.silver.Location
UNION ALL
SELECT 'Condition' AS TableName, 4017 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT ConditionID) AS UniqueKeys FROM workspace.silver.Condition
UNION ALL
SELECT 'Procedure' AS TableName, 19245 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT ProcedureID) AS UniqueKeys FROM workspace.silver.Procedure
UNION ALL
SELECT 'Observation' AS TableName, 60184 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT ObservationID) AS UniqueKeys FROM workspace.silver.Observation
UNION ALL
SELECT 'ObservationComponent' AS TableName, 25622 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT ObservationID, ComponentSequence) AS UniqueKeys FROM workspace.silver.ObservationComponent
UNION ALL
SELECT 'Medication' AS TableName, 3188 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT MedicationID) AS UniqueKeys FROM workspace.silver.Medication
UNION ALL
SELECT 'MedicationRequest' AS TableName, 6468 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT MedicationRequestID) AS UniqueKeys FROM workspace.silver.MedicationRequest
UNION ALL
SELECT 'MedicationMaster' AS TableName, 139 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT CodingSystem, MedicationCode) AS UniqueKeys FROM workspace.silver.MedicationMaster
UNION ALL
SELECT 'MedicationAdministration' AS TableName, 3188 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT MedicationAdministrationID) AS UniqueKeys FROM workspace.silver.MedicationAdministration
UNION ALL
SELECT 'Claim' AS TableName, 14016 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT ClaimID) AS UniqueKeys FROM workspace.silver.Claim
UNION ALL
SELECT 'ClaimItem' AS TableName, 48984 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT ClaimID, ItemSequence) AS UniqueKeys FROM workspace.silver.ClaimItem
UNION ALL
SELECT 'ClaimDiagnosis' AS TableName, 4017 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT ClaimID, DiagnosisSequence) AS UniqueKeys FROM workspace.silver.ClaimDiagnosis
UNION ALL
SELECT 'ClaimProcedure' AS TableName, 19245 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT ClaimID, ProcedureSequence) AS UniqueKeys FROM workspace.silver.ClaimProcedure
UNION ALL
SELECT 'ClaimSupportingInfo' AS TableName, 11706 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT ClaimID, InformationSequence) AS UniqueKeys FROM workspace.silver.ClaimSupportingInfo
UNION ALL
SELECT 'ExplanationOfBenefit' AS TableName, 14016 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT EOBID) AS UniqueKeys FROM workspace.silver.ExplanationOfBenefit
UNION ALL
SELECT 'EOBItem' AS TableName, 48984 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT EOBID, ItemSequence) AS UniqueKeys FROM workspace.silver.EOBItem
UNION ALL
SELECT 'EOBItemAdjudication' AS TableName, 230994 AS ExpectedRows, COUNT(*) AS ActualRows, COUNT(DISTINCT EOBID, ItemSequence, AdjudicationSequence) AS UniqueKeys FROM workspace.silver.EOBItemAdjudication;
