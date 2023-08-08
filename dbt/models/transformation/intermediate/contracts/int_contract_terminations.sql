{{
  config(
    materialized = 'table',
    unique_key = 'contract_termination_id',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with contract_terminations as (
    select *
    from {{ ref('stg_deel_public__contract_terminations') }}
),

termination_reasons as (
    select *
    from {{ ref('stg_deel_public__termination_reasons') }}
),

contracts as (
    select *
    from {{ ref('stg_deel_public__contract') }}
),

teams as (
    select *
    from {{ ref('base_team') }}
),

final as (
    select
        -- IDs
        ct.contract_termination_id,
        tr.termination_reason_id,
        t.organization_id,
        ct.initiated_by_profile_id,
        ct.contract_id,

        -- Strings
        c.contract_type,
        c.contract_type_group,
        tr.termination_reason,
        tr.termination_type,
        tr.frequency,
        ct.initiated_by_side,
        ct.description,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        ct.created_at,
        ct.updated_at

        -- Semi-structured data

    from
        contract_terminations as ct
        left join termination_reasons as tr
            on tr.termination_reason_id = ct.termination_reason_id
        left join contracts as c
            on c.contract_id = ct.contract_id
        left join teams as t
            on t.team_id = c.team_id
)

select *
from final
