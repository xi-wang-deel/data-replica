-- stg_deel_public_eor__payroll_reports.sql

{{ config(
    materialized = 'table',
    schema = 'deel_public',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id,
        icp_id,
        legal_entity_id,

        -- Strings
        icp_name,
        country,

        -- Numerics

        -- Booleans
        is_off_cycle,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        work_cycle_start::timestamp_tz as work_cycle_start,
        work_cycle_end::timestamp_tz as work_cycle_end,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

    from {{ source('deel_public_stream', 'payroll_reports') }}
    where "_meta/op" != 'd'
)

select *
from final
