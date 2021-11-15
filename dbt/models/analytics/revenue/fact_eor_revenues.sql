{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["revenue"],
) }}


select
    r.invoice_id,
    r.contract_id,
    r.created_at,
    r.eor_country,
    r.eor_type,
    r.management_fee_usd,
    r.eor_management_commission,
    r.adjustments_usd,
    r.amount_usd
from
    {{ ref('rev_eor_revenues') }} r
where
    r.stop_date is null
