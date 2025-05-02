-- stg_google_sheets_deel__gsheet_ops_slas_targets

{{
  config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as process_id,

        -- Strings
        timestamp_target,
        team,
        owner,
        platform,
        kpi,
        process,

        -- Numerics
        proposed_adherence_target,

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets', 'gsheet_ops_slas_targets') }}
)

select *
from final
