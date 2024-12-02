--contract_movements_monthly.sql

{{
  config(
    materialized= 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['daily']
  )
}}


with date_base as (
    select date
    from {{ ref('dim_date') }}
    where date between '2019-12-31' and current_date()
),

int_contract_movements_temp as (
    select
        date_trunc('month', activated_at_next) as activated_at_next,
        organization_id,
        contract_type_main,
        contract_type_group,
        is_initiating_contract_of_transition_flow,
        is_created_through_contract_transition_flow,
        count(distinct iff(contract_type_main_next = 'ic', contract_id_next, null)) as num_converted_contracts_to_ic,
        count(distinct iff(contract_type_main_next = 'shielded ic', contract_id_next, null)) as num_converted_contracts_to_shield,
        count(distinct iff(contract_type_main_next = 'eor', contract_id_next, null)) as num_converted_contracts_to_eor,
        count(distinct iff(contract_type_main_next = 'gp', contract_id_next, null)) as num_converted_contracts_to_gp,
        count(distinct iff(contract_type_main_next = 'hris', contract_id_next, null)) as num_converted_contracts_to_hris,
        count(distinct iff(contract_type_main_next = 'peo', contract_id_next, null)) as num_converted_contracts_to_peo,
        round(avg(avg_monthly_revenue_next - avg_monthly_revenue), 1) as avg_monthly_revenue_change_usd,
        round(sum(coalesce(total_revenue_next, 0)) - sum(coalesce(total_revenue, 0)), 1) as total_revenue_change_usd,
        round(avg(days_to_reactivate), 0) as avg_days_to_reactivate,
        round(avg(active_duration)) as avg_active_duration
    from {{ ref('int_contract_movements') }}
    group by all
),

fact_contracts_activity as (
    select
        date_trunc('month', date) as date,
        organization_id,
        count(distinct contract_id) as active_contract_count
    from {{ ref('fact_contracts_activity') }}
    where is_active_on_date = true
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_trunc(month, d.date)', 'fo.organization_id', 'cm.contract_type_group',
            'cm.is_created_through_contract_transition_flow', 'cm.is_initiating_contract_of_transition_flow']) }} as unique_key,
        date_trunc('month', d.date) as activation_month,
        fo.organization_id,
        cm.contract_type_main,
        cm.contract_type_group,
        cm.is_initiating_contract_of_transition_flow,
        cm.is_created_through_contract_transition_flow,
        fo.active_contract_count,
        cm.num_converted_contracts_to_ic,
        cm.num_converted_contracts_to_shield,
        cm.num_converted_contracts_to_eor,
        cm.num_converted_contracts_to_gp,
        cm.num_converted_contracts_to_hris,
        cm.num_converted_contracts_to_peo,
        cm.avg_monthly_revenue_change_usd,
        cm.total_revenue_change_usd,
        cm.avg_days_to_reactivate,
        cm.avg_active_duration

    from date_base as d
        left join int_contract_movements_temp as cm
            on d.date = cm.activated_at_next
        inner join fact_contracts_activity as fo
            on
                cm.organization_id = fo.organization_id
                and cm.activated_at_next = fo.date
)

select *
from final
