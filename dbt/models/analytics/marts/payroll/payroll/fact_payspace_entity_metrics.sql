-- fact_payspace_entity_metrics

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

customer_stats as (
    select *
    from {{ ref('stg_payspace_s3__customer_stats') }}
),

rev_line_stats as (
    select
        payspace_entity_id,
        transaction_month,
        revenue_type,
        sum(payslips_billed) as payslips_billed
    from {{ ref('stg_payspace_s3__revenue_line_stats') }}
    where
        payslips_billed != '-'
        and is_main_payment_option = true
    group by all
),

final as (
    select
        -- IDs
        cs.unique_key,
        cs.payspace_organization_id,
        cs.payspace_entity_id,

        -- Strings
        cs.payspace_entity_name,
        cs.revenue_type,
        ic.name as country,
        cs.billing_currency,
        cs.agency,

        -- Booleans
        cs.is_managed_payspace,
        cs.is_active,

        -- Numerics
        cs.employees_active,

        --For Payspace In December there was a credit note which was passed for missed billing which is not reducing the number of payslips but is rather being added to the number of payslips.
        case
            when rls.payslips_billed < 0 then rls.payslips_billed
            when cs.amount_local < 0 then rls.payslips_billed * -1
            else rls.payslips_billed
        end as payslips_billed,
        cs.amount_local,

        iff(cs.billing_currency not like 'USD%', conv.fx_rate_from_forex, 1) as fx_rate,
        round(cs.amount_local / fx_rate, 2) as revenue_usd,

        -- Dates
        cs.transaction_month
    from customer_stats as cs
        left join conversion as conv
            on
                cs.billing_currency = conv.to_currency
                and cs.transaction_month::date = conv.conversion_date
        left join rev_line_stats as rls
            on
                cs.payspace_entity_id = rls.payspace_entity_id
                and cs.transaction_month = rls.transaction_month
                and cs.revenue_type = rls.revenue_type
        left join {{ ref('stg_seeds_countries') }} as ic
            on cs.alpha_3_country_code = ic.alpha_3
)

select *
from final
