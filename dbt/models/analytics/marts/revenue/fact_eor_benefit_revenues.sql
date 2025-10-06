--fact_eor_benefit_revenues.sql
{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"],
) }}

with final as (
    select
        r.report_id,
        r.transaction_id,
        r.invoice_id,
        r.contract_id,
        r.contract_oid,
        r.invoice_created_at,
        r.invoice_issued_at,
        r.invoice_paid_at,
        r.client_name,
        r.client_email,
        r.client_country,
        r.job_title,
        r.employee_legal_name,
        r.employee_email,
        r.employment_type,
        r.employment_country,
        r.invoice_currency,
        r.contract_currency,
        r.fx_rate,
        r.health_benefit_usd,
        r.health_fee_usd,
        r.pension_fee_usd,
        r.health_fee_usd + r.pension_fee_usd as total_eor_grid_revenue,
        r.health_allowance_usd,
        r.insurance_premium_paid_usd,
        r.life_insurance_fee_usd,
        'hourly_reports' as source
        --r.revenue_premium_share_usd --NOT YET CATEGORIZED AS REVENUE - FOR BENEFIT INTERNAL USE ONLY
        -- Elijah removed the revenue_premium_share_usd logic from the upstream model on 2023-02-16. Please use logic from base_eor_healthcare_events in the future

    from
        {{ ref('rev_eor_benefit_hourly_reports') }} as r

    union all

    select
        r.report_id,
        r.transaction_id,
        r.invoice_id,
        r.contract_id,
        r.contract_oid,
        r.invoice_created_at,
        r.invoice_issued_at,
        r.invoice_paid_at,
        r.client_name,
        r.client_email,
        r.client_country,
        r.job_title,
        r.employee_legal_name,
        r.employee_email,
        r.employment_type,
        r.employment_country,
        r.invoice_currency,
        r.contract_currency,
        1 as fx_rate,
        r.health_benefit_usd,
        r.health_fee_usd,
        r.pension_fee_usd,
        r.health_fee_usd + r.pension_fee_usd as total_eor_grid_revenue,
        r.health_allowance_usd,
        r.insurance_premium_paid_usd,
        r.life_insurance_fee_usd,
        'service_reports' as source
        --r.revenue_premium_share_usd --NOT YET CATEGORIZED AS REVENUE - FOR BENEFIT INTERNAL USE ONLY
        -- Elijah removed the revenue_premium_share_usd logic from the upstream model on 2023-02-16. Please use logic from base_eor_healthcare_events in the future

    from
        {{ ref('rev_eor_benefit_service_reports') }} as r
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['report_id', 'source']) }} as unique_key
from final
