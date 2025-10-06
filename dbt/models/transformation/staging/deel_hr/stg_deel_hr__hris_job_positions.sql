-- stg_deel_hr__hris_job_positions

{{
  config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as job_position_id,

        -- IDs
        hris_job_request_id,
        hris_job_profile_id,
        organization_id,
        seniority_id,
        job_title_id,
        approval_request_id,

        -- Strings
        cost_range_upper_bound,
        cost_range_currency,
        status,
        cost_range_lower_bound,
        priority,
        reason,
        role_code,

        -- Numerics

        -- Booleans
        sensitive,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        start_date::timestamp_tz as start_date,

        -- Semi-structured data
        {{ fivetran_estuary_variant_mapping('employment_type') }} as employment_type

        -- Other

    from {{ source('deel_public_stream', 'hris_job_positions') }}
    where "_meta/op" != 'd'
)

select *
from final
