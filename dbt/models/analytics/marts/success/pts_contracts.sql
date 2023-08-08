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

with pts_contracts as (
    select *
    from {{ ref('int_pts_contracts') }}
),

contracts as (
    select *
    from {{ ref('fact_contracts') }}
),

final as (
    select
        -- IDs
        pts.pts_contracts_id,
        pts.organization_id,
        pts.contract_id,

        -- Strings
        pts.contract_type,
        c.contract_type_group,

        -- Numerics
        pts.eors_first_pay_cycle,
        pts.ics_first_pay_cycle,
        pts.shield_first_pay_cycle,
        pts.hris_first_pay_cycle,
        pts.pts_target_active_contracts,

        -- Booleans
        c.is_shielded,
        pts.is_active_on_target_date,
        pts.is_pts_complete,

        -- Dates
        pts.pts_target_first_payment_date

        -- Timestamps
        -- Semi-structured data
    from
        pts_contracts as pts
        left join contracts as c
            on pts.contract_id = c.contract_id

)

select *
from final
