CREATE OR REPLACE TABLE workspace.gold.ClaimsAndReimbursementDataMart
USING DELTA
AS
WITH ClaimItems AS
(
    SELECT
        ClaimID,
        COUNT(*) AS ClaimItemCount,
        SUM(NetAmount) AS ClaimLineAmount
    FROM workspace.silver.ClaimItem
    GROUP BY ClaimID
),
Adjudication AS
(
    SELECT
        EOBID,
        ROUND(SUM(CASE
            WHEN AdjudicationCode LIKE '%line_sbmtd_chrg_amt'
            THEN Amount
        END), 2) AS LineSubmittedAmount,

        ROUND(SUM(CASE
            WHEN AdjudicationCode LIKE '%line_alowd_chrg_amt'
            THEN Amount
        END), 2) AS LineAllowedAmount,

        ROUND(SUM(CASE
            WHEN AdjudicationCode LIKE '%line_prvdr_pmt_amt'
            THEN Amount
        END), 2) AS LineProviderPaymentAmount,

        ROUND(SUM(CASE
            WHEN AdjudicationCode LIKE '%line_coinsrnc_amt'
            THEN Amount
        END), 2) AS LineCoinsuranceAmount,

        ROUND(SUM(CASE
            WHEN AdjudicationCode LIKE '%line_bene_ptb_ddctbl_amt'
            THEN Amount
        END), 2) AS LineDeductibleAmount

    FROM workspace.silver.EOBItemAdjudication
    GROUP BY EOBID
),
Claims AS
(
    SELECT
        C.ClaimID,
        C.PatientID,
        C.OrganizationID,
        C.OrganizationName,
        C.ClaimType,
        C.Status AS ClaimStatus,
        C.CreatedDateTime AS ClaimCreatedDateTime,
        C.BillableStartDateTime,
        C.BillableEndDateTime,
        C.InsuranceName,

        E.EOBID,
        E.Outcome AS ClaimOutcome,

        C.TotalAmount AS BilledAmount,
        E.SubmittedAmount AS EOBSubmittedAmount,
        E.PaymentAmount AS EOBPaymentAmount,

        I.ClaimItemCount,
        I.ClaimLineAmount,

        A.LineSubmittedAmount,
        A.LineAllowedAmount,
        A.LineProviderPaymentAmount,
        A.LineCoinsuranceAmount,
        A.LineDeductibleAmount,

        A.LineCoinsuranceAmount +
            A.LineDeductibleAmount AS PatientResponsibility,

        ROUND(
            TRY_DIVIDE(
                A.LineProviderPaymentAmount,
                A.LineAllowedAmount
            ) * 100, 2
        ) AS ReimbursementPercentage,

        C.TotalAmount -
            E.SubmittedAmount AS HeaderSubmittedVariance,

        C.TotalAmount -
            A.LineSubmittedAmount AS LineSubmittedVariance,

        E.PaymentAmount -
            A.LineProviderPaymentAmount AS PaymentVariance,

        CASE
            WHEN A.EOBID IS NOT NULL THEN TRUE
            ELSE FALSE
        END AS HasLineAdjudication,

        CASE
            WHEN E.EOBID IS NULL THEN 'Missing EOB'
            WHEN E.SubmittedAmount IS NULL
                THEN 'Missing Submitted Amount'
            WHEN C.TotalAmount <> E.SubmittedAmount
                THEN 'Mismatch'
            ELSE 'Reconciled'
        END AS HeaderReconciliationStatus,

        CASE
            WHEN A.EOBID IS NULL
                THEN 'No Line Adjudication'
            WHEN A.LineSubmittedAmount IS NULL
                OR A.LineProviderPaymentAmount IS NULL
                OR E.PaymentAmount IS NULL
                THEN 'Incomplete Financial Data'
            WHEN C.TotalAmount = A.LineSubmittedAmount
                AND E.PaymentAmount = A.LineProviderPaymentAmount
                THEN 'Reconciled'
            ELSE 'Mismatch'
        END AS LineReconciliationStatus,

        C.Currency

    FROM workspace.silver.Claim AS C

    LEFT JOIN workspace.silver.ExplanationOfBenefit AS E
        ON C.ClaimID = E.ClaimID

    LEFT JOIN ClaimItems AS I
        ON C.ClaimID = I.ClaimID

    LEFT JOIN Adjudication AS A
        ON E.EOBID = A.EOBID
)
SELECT
    C.*,

    CURRENT_TIMESTAMP() AS ETLCreatedDateTime,
    CURRENT_USER() AS ETLCreatedBy,
    CAST(NULL AS TIMESTAMP) AS ETLUpdatedDateTime,
    CAST(NULL AS STRING) AS ETLUpdatedBy,
    SHA2(TO_JSON(STRUCT(C.*)), 256) AS ETLRecordHash,
    FALSE AS ETLIsDeleted

FROM Claims AS C;