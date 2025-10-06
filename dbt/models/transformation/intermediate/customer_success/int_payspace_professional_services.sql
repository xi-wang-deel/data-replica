-- int_payspace_professional_services.sql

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

payspace_professional_services as (
    select *
    from {{ ref('stg_google_sheets_deel__payspace_professional_services') }}
),

final as (
    select
        -- IDs
        pps.case_number,

        -- Strings
        pps.country,
        pps.case_title,
        pps.local_currency,
        pps.opportunity_owner_name,
        pps.payspace_edition,
        pps.implementation_modules,
        pps.opportunity_name,
        pps.account_name,
        pps.case_owner,

        -- Numbers
        pps.mrr_in_local_currency,

        iff(lower(pps.local_currency) != 'usd', c_mrr.fx_rate_from_forex, 1) as fx_rate_mrr,
        round(pps.mrr_in_local_currency / fx_rate_mrr, 2) as mrr_in_usd,
        datediff(days, pps.start_date, pps.close_date) as days_implementation_duration,

        -- Booleans
        pps.is_case_closed,

        -- Dates
        pps.case_created_date,
        pps.start_date,
        pps.close_date,

        -- Timestamps
        pps.fivetran_synced_at
    from
        payspace_professional_services as pps
        left join conversion as c_mrr
            on
                pps.local_currency = c_mrr.to_currency
                and pps.case_created_date = c_mrr.conversion_date
)

select *
from final
