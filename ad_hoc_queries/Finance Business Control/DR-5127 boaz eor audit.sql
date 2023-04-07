-- EOR
select distinct
    rev.CONTRACT_ID,
    rev.CONTRACT_OID,
    rev.CONTRACT_CURRENCY,
    fc.ACTUAL_START_DATE contract_start_date,
    fc.END_DATE contract_end_date,
    fcc.STATUS contract_status,

    pr.NAME client_name,
    pr.EMAIL client_email,

    rev.EOR_NAME,
    rev.EOR_COUNTRY,
    rev.EOR_TYPE,
    rev.EOR_EMAIL,
    rev.EMPLOYEE_LEGAL_NAME,
    rev.EMPLOYEE_EMAIL,

    rev.TRANSACTION_ID,
    rev.INVOICE_ID,
    rev.INVOICE_OID,
    rev.INVOICE_AMOUNT,
    rev.INVOICE_CURRENCY,
    rev.INVOICE_STATUS,
    rev.INVOICE_ISSUED_AT,

    rev.FX_RATE,
    rev.MANAGEMENT_FEE,
    rev.MANAGEMENT_FEE_USD,
    rev.EOR_MANAGEMENT_COMMISSION,
    rev.ADJUSTMENTS,
    rev.ADJUSTMENTS_USD,
    rev.AMOUNT,
    rev.AMOUNT_USD
from TRANSFORMATION.DBT_REVENUE.REV_EOR_REVENUES rev
left join ANALYTICS.DBT_POSTGRES_RDS.DIM_PROFILE pr on pr.PROFILE_ID = rev.PROFILE_ID
left join ANALYTICS.DBT_EOR.FACT_EOR_CONTRACTS fc on fc.CONTRACT_ID = rev.CONTRACT_ID
left join ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fcc on fcc.CONTRACT_ID = rev.CONTRACT_ID;

-- EOR grid
select distinct
    rev.CONTRACT_ID,
    rev.CONTRACT_OID,
    rev.CONTRACT_CURRENCY,
    fc.ACTUAL_START_DATE contract_start_date,
    fc.END_DATE contract_end_date,
    fcc.STATUS contract_status,

    rev.CLIENT_NAME,
    rev.CLIENT_EMAIL,

    rev.EMPLOYEE_LEGAL_NAME,
    rev.EMPLOYEE_EMAIL,

    rev.TRANSACTION_ID,
    rev.INVOICE_ID,
    rev.INVOICE_OID,
    rev.INVOICE_CURRENCY,
    rev.INVOICE_STATUS,
    rev.INVOICE_ISSUED_AT,

    rev.FX_RATE,
    rev.HEALTH_BENEFIT_USD,
    rev.HEALTH_FEE_USD,
    rev.PENSION_FEE_USD
from TRANSFORMATION.DBT_REVENUE.REV_EOR_REVENUE_GRID rev
left join ANALYTICS.DBT_EOR.FACT_EOR_CONTRACTS fc on fc.CONTRACT_ID = rev.CONTRACT_ID
left join ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fcc on fcc.CONTRACT_ID = rev.CONTRACT_ID;


-- service fees
select rev.TRANSACTION_ID,
       rev.PROFILE_ID,
       rev.INVOICE_ID,
       rev.INVOICE_OID,
       inv.STATUS as invoice_status,
       inv.ISSUED_AT as invoice_issued_at,
       rev.PAID_AT,
       rev.CONTRACT_ID,
       fc.EFFECTIVE_DATE contract_start_date,
       fc.COMPLETED_AT contract_end_date,
       fc.STATUS current_contract_status,

       rev.CURRENCY,
       rev.FX_RATE,
       rev.DEEL_FEE,
       rev.AMOUNT_USD as revenue_usd
from TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES rev
left join ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv on inv.INVOICE_ID = rev.INVOICE_ID
left join ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc on fc.CONTRACT_ID = rev.CONTRACT_ID
where to_char(rev.PAID_AT, 'YYYY') = '2021'
  and inv.DEEL_FEE != 0
and (IS_DEEL_SHIELD != true or IS_DEEL_SHIELD is null);
