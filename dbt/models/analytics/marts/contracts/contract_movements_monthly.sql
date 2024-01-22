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
        {{ dbt_utils.generate_surrogate_key(['d.date', 'cm.organization_id', 'cm.contract_type_group']) }} as unique_key,
        date_trunc('month', d.date) as activation_month,
        cm.organization_id,
        cm.contract_type_main,
        cm.contract_type_group,
        count(case when cm.contract_type_main_next = 'ic' then 1 end) as num_converted_contracts_to_ic,
        count(case when cm.contract_type_main_next = 'eor' then 1 end) as num_converted_contracts_to_eor,
        count(case when cm.contract_type_main_next = 'gp' then 1 end) as num_converted_contracts_to_gp,
        count(case when cm.contract_type_main_next = 'hris' then 1 end) as num_converted_contracts_to_hris,
        count(case when cm.contract_type_main_next = 'peo' then 1 end) as num_converted_contracts_to_peo,
        round(avg(cm.avg_monthly_revenue_next - cm.avg_monthly_revenue), 1) as avg_monthly_revenue_change_usd,
        round(sum(cm.total_revenue_next) - sum(cm.total_revenue), 1) as total_revenue_change_usd,
        round(avg(cm.days_to_reactivate), 0) as avg_days_to_reactivate
    from date_base as d
        left join {{ ref('int_contract_movements') }} as cm
            on d.date = cm.activated_at_next
    group by 1, 2, 3, 4, 5
)


select *
from final
