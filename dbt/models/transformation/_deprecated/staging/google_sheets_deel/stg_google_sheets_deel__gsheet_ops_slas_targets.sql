-- stg_google_sheets_deel__gsheet_ops_slas_targets

{{
  config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        process_id::number as process_id,

        -- Strings
        timestamp_target,
        team,
        owner,
        platform,
        kpi,
        process,
        cleaned_process,

        -- Numerics
        proposed_adherence_target,
        sla_value_target,
        sla_value_unit,
        nullif(sla_in_business_hours, '')::boolean as is_sla_in_business_hours,
        case
            when sla_value_unit = 'seconds' then sla_value_target
            when sla_value_unit = 'minutes' then sla_value_target * 60
            when sla_value_unit = 'hours' then sla_value_target * 3600
            when sla_value_unit = 'days' then sla_value_target * 86400
        end as sla_target_seconds,

        -- Booleans

        -- Dates

        -- Timestamps
        inserted_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'gsheet_ops_slas_targets') }}
)

select *
from final
