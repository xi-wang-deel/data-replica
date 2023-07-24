{{ config(
    materialized = "view",
    schema = "deel_hr",
    tags = ["hourly", "transform"]
) }}

select
    -- IDs
    id as snapshot_id,
    organization_id,

    -- Numerics
    offboarding_count,
    hiring_count,
    onboarding_count,
    active_count,

    -- Dates
    snapshot_date,

    -- Semi-structured data
    user_ids

from {{ ref('deel_hr__usage_snapshot') }}
