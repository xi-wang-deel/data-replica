-- stg_deel_hr__hris_job_profiles

{{
  config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as job_profile_id,

        -- IDs
        organization_id,
        hris_job_family_id,

        -- Strings
        role_code,
        job_title,
        job_description,
        cost_range_currency,
        cost_range_upper_bound,
        cost_range_lower_bound,

        -- Numerics
        seniority,

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'hris_job_profiles') }}
    where "_meta/op" != 'd'
)

select *
from final
