{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['salesforce'],
    enabled = false,
) }}

with day_before_snapshot as (
    select
        date_trunc('month', a.date)::date as month,
        b.sales_lead,
        b.team,
        b.user_id,
        b.segment,
        b.sub_region,
        b.name,
        sum(a.total_revenue) as revenue
    from
        {{ ref('fact_organization_activity') }} a
        left join {{ ref('int_salesforce_users_daily') }} b
            on a.account_owner_id = b.user_id
            and b.partition_date = current_date - 2
    {{ dbt_utils.group_by(n=7) }}
),

yesterday_snapshot as (
    select
        date_trunc('month', a.date)::date as month,
        b.sales_lead,
        b.team,
        b.user_id,
        b.segment,
        b.sub_region,
        b.name,
        sum(a.total_revenue) as revenue
    from
        {{ ref('fact_organization_activity') }} a
        left join {{ ref('int_salesforce_users_daily') }} b
            on a.account_owner_id = b.user_id
            and b.partition_date = current_date - 1
    {{ dbt_utils.group_by(n=7) }}
    order by 1
),

final as (
    select
        cs.month,
        cs.name,
        case
            when cs.team != ps.team then 'sales_team_change'
            when cs.sales_lead != ps.sales_lead then 'sales_lead_change'
            when cs.segment != ps.segment then 'segment_change'
            when cs.sub_region != ps.sub_region then 'subregion_change'
        end as type_of_change,
        case
            when cs.team != ps.team then ps.team
            when cs.sales_lead != ps.sales_lead then ps.sales_lead
            when cs.segment != ps.segment then ps.segment
            when cs.sub_region != ps.sub_region then ps.sub_region
        end as previous_value,
        case
            when cs.team != ps.team then cs.team
            when cs.sales_lead != ps.sales_lead then cs.sales_lead
            when cs.segment != ps.segment then cs.segment
            when cs.sub_region != ps.sub_region then cs.sub_region
        end as new_value,
        cs.revenue
    from yesterday_snapshot as cs
        left join day_before_snapshot as ps
            on cs.user_id = ps.user_id
            and cs.month = ps.month
    where
        cs.revenue is not null
        and (cs.team != ps.team
            or cs.sales_lead != ps.sales_lead
            or cs.sub_region != ps.sub_region
            or cs.segment != ps.segment)
)

select * from final
