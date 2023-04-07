-- contractor invoices
-- SQL copied from Looker: https://deel.cloud.looker.com/explore/deel/fact_invoices?toggle=fil&qid=bn50MALC2O3GrxQF5MsGDd

SELECT
    fact_invoices."INVOICE_ID"  AS "invoice_id",
    fact_invoices."INVOICE_OID"  AS "invoice_oid",
    fact_invoices.STATUS as invoice_status,
        (TO_CHAR(TO_DATE(CAST(fact_invoices."ISSUED_AT" AS TIMESTAMP_NTZ) ), 'YYYY-MM-DD')) AS "issued_date",
        (TO_CHAR(TO_DATE(fact_invoices."PAID_AT" ), 'YYYY-MM-DD')) AS "paid_date",
    fact_contracts."CONTRACT_ID"  AS "contract_id",
    fact_contracts."NAME"  AS "contract_name",
    child_contractor."NAME"  AS "contractor_name",
    child_contractor."EMAIL"  AS "contractor_email",
    organization."NAME"  AS "organization",
    client."NAME"  AS "client_name",
    client."EMAIL"  AS "client_email",
    fact_invoices."PAYMENT_CURRENCY"  AS "payment_currency",
    fact_invoices."FX_RATE_PAYMENT"  AS "fx_rate_payment",
    fact_invoices.AMOUNT as amount_local_currency,
    fact_invoices.AMOUNT_USD
FROM analytics."DBT_POSTGRES_RDS"."FACT_INVOICES" AS fact_invoices
LEFT JOIN analytics."DBT_POSTGRES_RDS"."DIM_TEAM" AS team
    ON (fact_invoices."TEAM_ID") = (team."TEAM_ID")
LEFT JOIN analytics."DBT_POSTGRES_RDS"."FACT_CONTRACTS" AS fact_contracts
    ON (fact_invoices."CONTRACT_ID") = (fact_contracts."CONTRACT_ID")
LEFT JOIN ANALYTICS."DBT_POSTGRES_RDS"."DIM_ORGANIZATION" AS organization
    ON (team."ORGANIZATION_ID") = (organization."ORGANIZATION_ID")
LEFT JOIN analytics."DBT_POSTGRES_RDS"."DIM_PROFILE" AS client
    ON (fact_invoices."CLIENT_PROFILE_ID") = (client."PROFILE_ID")
LEFT JOIN analytics."DBT_POSTGRES_RDS"."DIM_PROFILE" AS child_contractor
    ON (fact_invoices."CONTRACTOR_PROFILE_ID") = (child_contractor."PROFILE_ID")
WHERE (fact_invoices."CONTRACT_ID" ) > 0
and to_char(fact_invoices.PAID_AT, 'YYYY') = '2021'
and fact_invoices.STATUS = 'paid';

-- withdrawals from 2021
-- SQL copied from: https://deel.cloud.looker.com/explore/deel/fact_withdrawal?qid=wC5TtUNwmzDNk8KmRvttbk&toggle=fil
SELECT
    fact_withdrawal."WITHDRAWAL_ID"  AS "withdrawal_id",
    fact_withdrawal."PAYMENT_METHOD"  AS "payment_method",
    fact_withdrawal."STATUS"  AS "status",
    contractor."NAME"  AS "contractor_name",
    contractor."EMAIL"  AS "contractor_email",
    fact_withdrawal.PAID_AT,
    fact_withdrawal."TRANSACTION_CURRENCY"  AS "transaction_currency",
    fact_withdrawal.conversion_rate,
    fact_withdrawal.transaction_amount,
    fact_withdrawal.withdrawal_amount_usd
FROM analytics."DBT_POSTGRES_RDS"."FACT_WITHDRAWAL"
     AS fact_withdrawal
LEFT JOIN analytics."DBT_POSTGRES_RDS"."DIM_PROFILE"
     AS contractor ON (fact_withdrawal."WITHDRAWER_PROFILE_ID") = (contractor."PROFILE_ID")
WHERE to_char(fact_withdrawal.PAID_AT, 'YYYY') = '2021'
and STATUS = 'paid'