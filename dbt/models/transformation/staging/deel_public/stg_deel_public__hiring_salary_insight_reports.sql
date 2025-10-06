-- stg_deel_public__hiring_salary_insight_reports

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as hiring_salary_insight_report_id,
        profile_id,
        organization_id,

        -- Strings
        type as upload_type,
        url,
        status as report_status,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        sent_at::timestamp_tz as sent_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'hiring_salary_insight_reports') }}
    where "_meta/op" != 'd'
)

select *
from final
