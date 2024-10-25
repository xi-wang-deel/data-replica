-- payspace_professional_services.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with payspace_professional_services as (
    select *
    from {{ ref('int_payspace_professional_services') }}
),

final as (
    select
        -- IDs
        case_number,

        -- Strings
        country,
        case_title,
        local_currency,
        opportunity_owner_name,
        payspace_edition,
        implementation_modules,
        opportunity_name,
        account_name,
        case_owner,

        -- Numbers
        mrr_in_local_currency,
        mrr_in_usd,
        days_implementation_duration,

        -- Booleans
        is_case_closed,

        -- Dates
        case_created_date,
        start_date,
        close_date
    from payspace_professional_services
)

select *
from final
