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

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_trunc(''month'', d.date)', 'cm.organization_id', 'cm.contract_type_group']) }} as unique_key,
        date_trunc('month', d.date) as activation_month,
        cm.organization_id,
        cm.contract_type_main,
        cm.contract_type_group,
        count(distinct fo.contract_id) as active_contract_count,
        count(distinct case when cm.contract_type_main_next = 'ic' then cm.contract_id_next end) as num_converted_contracts_to_ic,
        count(distinct case when cm.contract_type_main_next = 'shielded ic' then cm.contract_id_next end) as num_converted_contracts_to_shield,
        count(distinct case when cm.contract_type_main_next = 'eor' then cm.contract_id_next end) as num_converted_contracts_to_eor,
        count(distinct case when cm.contract_type_main_next = 'gp' then cm.contract_id_next end) as num_converted_contracts_to_gp,
        count(distinct case when cm.contract_type_main_next = 'hris' then cm.contract_id_next end) as num_converted_contracts_to_hris,
        count(distinct case when cm.contract_type_main_next = 'peo' then cm.contract_id_next end) as num_converted_contracts_to_peo,
        round(avg(cm.avg_monthly_revenue_next - cm.avg_monthly_revenue), 1) as avg_monthly_revenue_change_usd,
        round(sum(cm.total_revenue_next) - sum(cm.total_revenue), 1) as total_revenue_change_usd,
        round(avg(cm.days_to_reactivate), 0) as avg_days_to_reactivate,
        round(avg(cm.active_duration)) as avg_active_duration

    from date_base as d
        left join {{ ref('int_contract_movements') }} as cm
            on d.date = cm.activated_at_next
        inner join {{ ref('fact_contracts_activity') }} as fo
            on
                cm.organization_id = fo.organization_id
                and cm.activated_at_next = fo.date
    group by 1, 2, 3, 4, 5
)


select *
from final
