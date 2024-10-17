-- int_eor_contract_org_referential.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        ec.eor_contract_id,
        ec.contract_id,
        ec.employee_contract_id,
        base_team.team_id,
        base_team.organization_id
    from {{ ref('stg_deel_public__eor_contracts') }} as ec
        left join {{ ref('stg_deel_public__contract') }} as c
            on ec.contract_id = c.contract_id
        left join {{ ref('base_team') }} as base_team
            on c.team_id = base_team.team_id
)

select *
from final
