{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}
-- To Do: Once refactored snapshot is ready, update staging file to pull refactored columns and refactored snapshot data.
-- To Do: Add .yaml file, documentation and testing
select
    -- IDs
    team_id,
    company_id,
    organization_id,
    owner_id,

    -- Strings
    name,
    country,
    pic_url,

    -- Numerics
    deel_fee_percent,
    invoicereviewdays,

    -- Booleans
    is_auto_pay_enabled,
    is_deel_shield,

    -- Dates

    -- Timestamps
    created_at,
    updated_at,

    -- Semi-structured data
    company

from {{ active_snapshot('teams_snapshot') }}
