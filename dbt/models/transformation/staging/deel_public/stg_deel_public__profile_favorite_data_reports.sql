-- stg_deel_public__profile_favorite_data_reports.sql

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
        profile_id,
        report_id,

        -- Timestamps
        created_at,
        updated_at,

        -- Booleans
        _fivetran_deleted,
        _fivetran_synced

    from {{ source('deel_public', 'profile_favorite_data_reports') }}
    where _fivetran_deleted = false
)

select *
from final
