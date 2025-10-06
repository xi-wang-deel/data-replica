-- stg_google_sheets_deel__payspace_managed_payroll.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['case_title','case_created_date']) }} as unique_key,

        -- Strings
        country,
        account_manager_full_name as account_manager_name,
        case_title,
        implementation_type,
        local_currency,
        payspace_edition,
        opportunity_name,
        opportunity_owner_full_name as opportunity_owner_name,
        stage as implementation_stage,
        account_name,
        business_manager_full_name as business_manager_name,

        -- Numbers
        nullif(replace(mrr_local, ',', ''), '')::float as mrr_in_local_currency,

        -- Booleans

        -- Dates
        to_date(case_created_date, 'mon dd, yyyy') as case_created_date,
        to_date(expected_go_live_date, 'mon dd, yyyy') as expected_go_live_date,

        -- Timestamps
        inserted_at::timestamp_tz as fivetran_synced_at

    from {{ source('google_sheets_inhouse_ingestion', 'payspace_managed_payroll_input') }}
)

select *
from final
