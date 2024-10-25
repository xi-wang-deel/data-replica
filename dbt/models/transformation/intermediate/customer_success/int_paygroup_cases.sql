-- int_paygroup_cases.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

paygroup_cases as (
    select *
    from {{ ref('stg_google_sheets_deel__paygroup_cases') }}
),

final as (
    select
        -- IDs
        pc.case_number,

        -- Strings
        pc.client_legal_name,
        pc.client_group_name,
        pc.country,
        pc.implementation_manager_email,
        pc.implementation_phase,
        pc.actual_implementation_phase,
        pc.paying_frequency,
        pc.client_billing_currency,
        pc.currency,
        pc.mrr_currency,
        pc.module,
        pc.contract_billing_type,
        pc.implementation_status,

        -- Numbers
        pc.min_processing_fee_in_local_currency,
        pc.estimated_mrr_in_local_currency,
        pc.estimated_implementation_setup_fee_in_local_currency,
        pc.estimated_hc_mrr_in_local_currency,
        pc.charge_per_employee_per_month_in_local_currency,
        pc.headcount_per_month,
        pc.headcount_from_sales,

        iff(lower(pc.mrr_currency) != 'usd', c_mrr.fx_rate_from_forex, 1) as fx_rate_mrr,
        iff(lower(pc.currency) != 'usd', c_fee.fx_rate_from_forex, 1) as fx_rate_fee,
        round(pc.estimated_mrr_in_local_currency::float / fx_rate_mrr, 2) as estimated_mrr_in_usd,
        round(pc.estimated_hc_mrr_in_local_currency::float / fx_rate_mrr, 2) as estimated_hc_mrr_in_usd,
        round(pc.min_processing_fee_in_local_currency::float / fx_rate_fee, 2) as min_processing_fee_in_usd,
        round(pc.estimated_implementation_setup_fee_in_local_currency::float / fx_rate_fee, 2) as estimated_implementation_setup_fee_in_usd,
        round(pc.charge_per_employee_per_month_in_local_currency::float / fx_rate_fee, 2) as charge_per_employee_per_month_in_usd,

        -- Dates
        pc.estimated_live_date_implementation,
        pc.estimated_live_date_sales,
        pc.actual_go_live_date,
        pc.contract_date,

        -- Timestamps
        pc.fivetran_synced_at
    from
        paygroup_cases as pc
        left join conversion as c_mrr
            on
                pc.mrr_currency = c_mrr.to_currency
                and pc.contract_date = c_mrr.conversion_date
        left join conversion as c_fee
            on
                pc.currency = c_fee.to_currency
                and pc.contract_date = c_fee.conversion_date
)

select *
from final
