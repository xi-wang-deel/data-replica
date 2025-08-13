--  stg_deel_public__ic_hourly_report_details.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as hourly_report_detail_id,
        creator_profile_id,
        hourly_report_id,
        organization_id,

        -- Strings
        source_type,

        -- Booleans
        is_auto_approved,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'ic_hourly_report_details') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
