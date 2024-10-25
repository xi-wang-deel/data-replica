-- int_payspace_managed_payroll.sql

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

payspace_managed_payroll as (
    select *
    from {{ ref('stg_google_sheets_deel__payspace_managed_payroll') }}
),

final as (
    select
        -- IDs
        pmp.unique_key,

        -- Strings
        pmp.country,
        pmp.account_manager_name,
        pmp.case_title,
        pmp.implementation_type,
        pmp.local_currency,
        pmp.payspace_edition,
        pmp.opportunity_name,
        pmp.opportunity_owner_name,
        pmp.implementation_stage,
        pmp.account_name,
        pmp.business_manager_name,

        -- Numbers
        pmp.mrr_in_local_currency,

        iff(lower(pmp.local_currency) != 'usd', c_mrr.fx_rate_from_forex, 1) as fx_rate_mrr,
        round(pmp.mrr_in_local_currency / fx_rate_mrr, 2) as mrr_in_usd,
        datediff(days, pmp.case_created_date, pmp.expected_go_live_date) as days_implementation_duration,

        -- Dates
        pmp.case_created_date,
        pmp.expected_go_live_date,

        -- Timestamps
        pmp.fivetran_synced_at
    from
        payspace_managed_payroll as pmp
        left join conversion as c_mrr
            on
                pmp.local_currency = c_mrr.to_currency
                and pmp.case_created_date = c_mrr.conversion_date
)

select *
from final
