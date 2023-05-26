{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['hofy', 'hourly']
) }}


select
    -- IDs
    unique_key,
    hofy_equipment_id,
    contract_id,
    organization_id,

    -- Strings

    -- Numerics

    -- Booleans
    is_month_last_day_or_now,

    -- Dates
    date,

    -- Timestamps
    created_at,
    collection_requested_at,
    delivered_at,
    monthly_invoicing_start_date

    -- Semi-structured data

from {{ ref('int_hofy_activity') }}
