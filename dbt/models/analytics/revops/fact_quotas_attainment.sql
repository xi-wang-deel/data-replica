{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revops",
    tags = ["revenue"]
) }}

with revenue_monthly as (
    select
        date_trunc('month', sales_revenue_date) as sales_revenue_month,
        contract_owner_id,
        round(sum(crediting_revenue_in_usd),2) as crediting_revenue,
        round(sum(case
                    when date_part('day', current_date) >= date_part('day', sales_revenue_date)
                        then crediting_revenue_in_usd
                    end),2) as crediting_revenue_mtd
    from
        {{ ref('base_sales_reporting') }}
    where
        sales_revenue_date is not null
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
        and sq.month::date = rm.sales_revenue_month
where sq.user_id != 'Not Found'