{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['salesforce'],
) }}

with previous_snapshot as (
    select
        date_trunc('month', a.date)::date as month,
        b.sales_lead_c,
        b.team_c,
        b.user_id,
        b.name,
        b.username,
        sum(a.total_revenue) as revenue
    from {{ ref('fact_organization_activity') }} a
    left join {{ ref('sf_users_snapshot') }} as b
          on b.user_id = a.account_owner_id
             and ifnull(b.dbt_valid_to::date, current_date - 1)::date >= current_date - 1
             and b.dbt_valid_from::date < current_date - 1
    group by 1,2,3,4,5,6
),
-- Tracks all revenue credited to salesforce users for the most up to date snapshot
-- It is worth to notice this snapshot is the one being displayed in looker
current_snapshot as (
    select
        date_trunc('month', a.date)::date as month,
        b.sales_lead_c,
        b.team_c,
        b.user_id,
        b.name,
        b.username,
        sum(a.total_revenue) as revenue
    from {{ ref('fact_organization_activity') }} a
    left join {{ ref('sf_users_snapshot') }} as b
          on b.user_id = a.account_owner_id
             and b.dbt_valid_to is null
    group by 1,2,3,4,5,6
    order by 1
),

final as (
-- Shows any sales team difference between the last snapshot date and current snapshot
    select
        cs.month,
        cs.name,
        case
            when cs.team_c != ps.team_c then 'sales_team_change'
            when cs.sales_lead_c != ps.sales_lead_c then 'sales_lead_change'
        end as type_of_change,
        case
            when cs.team_c != ps.team_c then cs.team_c
            when cs.sales_lead_c != ps.sales_lead_c then cs.sales_lead_c
        end as previous_value,
                case
            when cs.team_c != ps.team_c then ps.team_c
            when cs.sales_lead_c != ps.sales_lead_c then ps.sales_lead_c
        end as new_value,
        cs.revenue
    from current_snapshot as cs
    left join previous_snapshot as ps
        on cs.user_id = ps.user_id
            and cs.month = ps.month
    where
        cs.revenue is not null
        and (cs.team_c != ps.team_c
            or cs.sales_lead_c != ps.sales_lead_c)
)

select * from final
