-- first_contract_type_per_country

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contracts_activity.organization_id', 'fact_contracts.contract_country']) }} as unique_key,
        contracts_activity.organization_id,
        contract_milestones.activated_at,
        fact_contracts.contract_country as country,
        min(contract_milestones.activated_at) as first_contract_activated_at,
        min(case
            when contract_milestones.contract_type_group = 'hris'
                then contract_milestones.activated_at
        end) as hris_first_contract_activated_at,
        min(case
            when contract_milestones.contract_type_group = 'gp'
                then contract_milestones.activated_at
        end) as gp_first_contract_activated_at,
        min(case
            when contract_milestones.contract_type_group = 'eor'
                then contract_milestones.activated_at
        end) as eor_first_contract_activated_at,
        min(case
            when
                contract_milestones.contract_type_group not in
                ('hris', 'gp', 'eor')
                then contract_milestones.activated_at
        end) as ic_first_contract_activated_at
    from {{ ref('int_contract_activity_daily') }} as contracts_activity
        inner join {{ ref('int_contract_milestone_dates') }} as contract_milestones
            on contracts_activity.contract_oid = contract_milestones.contract_oid
        inner join {{ ref('int_contracts') }} as fact_contracts
            on contracts_activity.contract_id = fact_contracts.contract_id
    where contracts_activity.is_active_on_date = true
    group by
        contracts_activity.organization_id,
        fact_contracts.contract_country,
        contract_milestones.activated_at
    qualify row_number() over (
        partition by
            contracts_activity.organization_id,
            fact_contracts.contract_country
        order by
            contract_milestones.activated_at
    ) = 1
)

select * from final
