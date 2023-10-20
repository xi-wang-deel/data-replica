-- int_contract_terminations.sql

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
        contract_terminations.contract_termination_id,
        termination_reasons.termination_reason_id,
        teams.organization_id,
        contract_terminations.initiated_by_profile_id,
        contract_terminations.contract_id,

        -- Strings
        contracts.contract_type,
        contracts.contract_type_group,
        termination_reasons.termination_reason,
        termination_reasons.termination_type,
        termination_reasons.frequency,
        contract_terminations.initiated_by_side,
        contract_terminations.description,
        -- Numerics

        -- Booleans
        coalesce(termination_reasons.is_addressable, false) as is_addressable, -- coalesce so terms with no reason are not addressable

        -- Dates

        -- Timestamps
        contract_terminations.created_at,
        contract_terminations.updated_at

        -- Semi-structured data

    from
        contract_terminations
        left join termination_reasons
            on contract_terminations.termination_reason_id = termination_reasons.termination_reason_id
        left join contracts
            on contract_terminations.contract_id = contracts.contract_id
        left join teams
            on contracts.team_id = teams.team_id
)

select *
from final
