-- running_active_clients.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['daily']
  )
}}

with insights_org_min_timestamp as (

    select
        organization_id,
        min(created_at) as initial_chat_timestamp

    from {{ ref( 'fact_deel_ai_conversations' ) }}

    group by 1
),


daily_clients as (
    select distinct
        a.date as day,
        a.client_profile_id as client_id,
        b.has_insights_enabled,
        '2023-02-28'::timestamp as insights_initial_timestamp,
        case
            when
                b.has_insights_enabled
                and b.insights_enabled_at is null                    --insights_enabled_at is always null before 2024 Feb; insights enabled before this date will still have null values in this column
                and i.initial_chat_timestamp is not null              --we believe the first deel ai chat date would be a good estimate of the insight enable timestamp
                then i.initial_chat_timestamp

            when
                b.has_insights_enabled
                and b.insights_enabled_at is null                    --insights_enabled_at is always null before 2024 Feb; insights enabled before this date will still have null values in this column
                and i.initial_chat_timestamp is null                  --if no first initial chat
                and b.created_date >= insights_initial_timestamp     --default to org creation date if its after insights initial timestamp
                then b.created_date

            when
                b.has_insights_enabled
                and b.insights_enabled_at is null                    --insights_enabled_at is always null before 2024 Feb; insights enabled before this date will still have null values in this column
                and i.initial_chat_timestamp is null                  --if no first initial chat
                and b.created_date < insights_initial_timestamp      --default to insights initial timestamp if its before insights initial timestamp
                then insights_initial_timestamp

            else
                b.insights_enabled_at

        end as default_insights_enabled_at

    from {{ ref( 'int_all_contracts_activity' ) }} as a
        left join {{ ref('dim_organization') }} as b
            on a.organization_id = b.organization_id
        left join insights_org_min_timestamp as i
            on b.organization_id = i.organization_id
    where a.client_profile_id is not null
),

dim_date as (
    select date
    from {{ ref('dim_date') }}
    where
        date <= current_date
        and date >= '2018-11-14'
),

c30d as (
    select
        dateadd('day', -29, dd.date) as window_start_date_30d,
        dd.date as window_end_date,
        count(distinct dc30.client_id) as running_30d_active_clients,
        count(distinct case when dc30.has_insights_enabled and dd.date >= dc30.default_insights_enabled_at then dc30.client_id end)
        --if has_insights_enabled is true and insights_enabled_at is null then the insights_enabled_at happened before 2024 Feb
            as running_30d_insights_enabled_active_clients
    from
        dim_date as dd
        inner join daily_clients as dc30
            on dc30.day between window_start_date_30d and window_end_date
    group by 1, 2
)
,

c14d as (
    select
        dateadd('day', -13, dd.date) as window_start_date_14d,
        dd.date as window_end_date,
        count(distinct dc14.client_id) as running_14d_active_clients,
        count(distinct case when dc14.has_insights_enabled and dd.date >= dc14.default_insights_enabled_at then dc14.client_id end)
        --if has_insights_enabled is true and insights_enabled_at is null then the insights_enabled_at happened before 2024 Feb
            as running_14d_insights_enabled_active_clients
    from
        dim_date as dd
        inner join daily_clients as dc14
            on dc14.day between window_start_date_14d and window_end_date

    group by 1, 2
),

c7d as (
    select
        dateadd('day', -6, dd.date) as window_start_date_7d,
        dd.date as window_end_date,
        count(distinct dc7.client_id) as running_7d_active_clients,
        count(distinct case when dc7.has_insights_enabled and dd.date >= dc7.default_insights_enabled_at then dc7.client_id end)
        --if has_insights_enabled is true and insights_enabled_at is null then the insights_enabled_at happened before 2024 Feb
            as running_7d_insights_enabled_active_clients
    from
        dim_date as dd
        inner join daily_clients as dc7
            on dc7.day between window_start_date_7d and window_end_date

    group by 1, 2
),

final as (

    select
        dd.date as window_end_date,
        c7d.window_start_date_7d,
        c7d.running_7d_active_clients,
        c7d.running_7d_insights_enabled_active_clients,
        c14d.window_start_date_14d,
        c14d.running_14d_active_clients,
        c14d.running_14d_insights_enabled_active_clients,
        c30d.window_start_date_30d,
        c30d.running_30d_active_clients,
        c30d.running_30d_insights_enabled_active_clients


    from dim_date as dd
        left join c30d on dd.date = c30d.window_end_date
        left join c14d on dd.date = c14d.window_end_date
        left join c7d on dd.date = c7d.window_end_date


)

select *

from final
