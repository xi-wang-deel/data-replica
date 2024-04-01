{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revops',
    tags = ['do_not_run'],
    enabled = false
) }}

with revenue_monthly as (
    select
        date_trunc('month', crediting_date) as crediting_month,
        contract_owner_id,
        round(sum(credited_revenue),2) as crediting_revenue,
        round(sum(case
                    when date_part('day', current_date) >= date_part('day', crediting_date)
                        then credited_revenue
                    end),2) as crediting_revenue_mtd
    from
        {{ ref('base_sales_reporting') }}
    where
        crediting_date is not null
        and contract_owner_id is not null
    group by 1, 2
    order by 1 desc
)

select
    sq.user_id,
    sq.region,
    sq.sub_region,
    sq.territory,
    sq.segment,
    sq.sales_leader,
    sq.quota_cntry_l_1,
    sq.quota_cntry_l_2,
    sq.quota_mgr_l_1,
    sq.quota_mgr_l_2,
    sq.quota_mgr_l_3,
    sq.manager,
    sq.role,
    sq.name,
    sq.overassign,
    sq.month::date as month,
    sq.quota,
    sq.overassign_quota,
    rm.crediting_revenue,
    rm.crediting_revenue_mtd
from
    {{ ref('dim_sales_quotas') }} as sq
    left join revenue_monthly rm
        on sq.user_id = rm.contract_owner_id
        and sq.month::date = rm.crediting_month