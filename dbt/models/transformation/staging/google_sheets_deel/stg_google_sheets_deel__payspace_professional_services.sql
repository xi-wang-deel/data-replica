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
        nullif(replace(replace(mrr_local, ')', ''), ',', ''), '')::float as mrr_in_local_currency,

        -- Booleans
        case
            when lower(close_case) = 'yes' then true
            when lower(close_case) = 'no' then false
        end as is_case_closed,

        -- Dates
        to_date(nullif(case_created_date_cest, ''), 'mon dd, yyyy') as case_created_date,
        to_date(nullif(start_date_cest, ''), 'mon dd, yyyy') as start_date,
        to_date(nullif(close_date_cest, ''), 'mon dd, yyyy') as close_date,

        -- Timestamps
        inserted_at::timestamp_tz as fivetran_synced_at

    from {{ source('google_sheets_inhouse_ingestion', 'payspace_professional_services_input') }}
)

select *
from final
