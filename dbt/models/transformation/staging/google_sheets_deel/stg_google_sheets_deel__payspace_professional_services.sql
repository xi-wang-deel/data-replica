-- stg_google_sheets_deel__payspace_professional_services.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        case_number,

        -- Strings
        country,
        case_title,
        local_currency,
        opportunity_owner as opportunity_owner_name,
        payspace_edition,
        implementation_modules,
        opportunity_name,
        account_name,
        requested_consultant as case_owner,

        -- Numbers
        (replace(replace(mrr_local, ')', ''), ',', ''))::float as mrr_in_local_currency,

        -- Booleans
        case
            when lower(close_case) = 'yes' then true
            when lower(close_case) = 'no' then false
        end as is_case_closed,

        -- Dates
        to_date(case_created_date_cest, 'mon dd, yyyy') as case_created_date,
        to_date(start_date_cest, 'mon dd, yyyy') as start_date,
        to_date(close_date_cest, 'mon dd, yyyy') as close_date,

        -- Timestamps
        _fivetran_synced as fivetran_synced_at

    from {{ source('google_sheets', 'payspace_professional_services_input') }}
)

select *
from final
