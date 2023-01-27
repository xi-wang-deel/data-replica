{{ config(
    materialized = "table",
    schema = "deel_public",
    tags = ['hourly']
) }}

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
    _fivetran_deleted,

    -- Dates

    -- Timestamps
    work_cycle_start,
    work_cycle_end,
    created_at,
    updated_at,
    _fivetran_synced

from {{ source('deel_public', 'payroll_reports') }}
where _fivetran_deleted = false