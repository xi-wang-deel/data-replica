-- int_mobility_case_agents

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'unique_key',
    tags = ['hourly', 'mobility']
  )
}}

with mobility_case_agents as (
    select
        case_id,
        agent_id,
        organization_id,
        created_at as case_agent_created_at,
        updated_at as case_agent_updated_at
    from {{ ref('stg_deel_mobility__case_agents') }}
),

agent_detail as (
    select
        a.agent_id,
        pp.profile_uuid,
        pp.signature as agent_name,
        a.role as agent_role
    from {{ ref('stg_deel_mobility__agents') }} as a
      inner join {{ ref('stg_deel_public__profile') }} as pp
        on a.public_profile_id = pp.profile_uuid
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ca.case_id', 'ca.agent_id']) }} as unique_key,
        ca.case_id,
        ca.agent_id,
        ad.agent_name,
        ad.agent_role,
        ca.organization_id,
        ca.case_agent_created_at,
        ca.case_agent_updated_at

    from mobility_case_agents as ca
      left join agent_detail as ad
      on ca.agent_id = ad.agent_id
)

select * from final
