-- pts_contracts

{{
  config(
    materialized = 'table',
    unique_key = 'pts_contracts_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['hourly']
  )
}}

select
    -- IDs
    pts_contracts_id,
    organization_id,
    contract_id,

    -- Strings
    contract_type,
    contract_type_group,

    -- Numerics
    eors_first_pay_cycle,
    ics_first_pay_cycle,
    shield_first_pay_cycle,
    hris_first_pay_cycle,
    pts_target_active_contracts,

    -- Booleans
    is_shielded,
    is_active_on_target_date,
    is_pts_complete,

    -- Dates
    pts_target_first_payment_date

    -- Timestamps
    -- Semi-structured data
from {{ ref('int_pts_contracts') }}
