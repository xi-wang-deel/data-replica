--int_lifecycle_evergreen_targets

{{ config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['daily']
) }}

with date_base as (
    select
        date_trunc(month, date) as date_month,
        count(*) as days_in_month,
        iff(
            date_trunc(month, date) = date_trunc(month, current_date),
            dayofmonth(current_date) / count(*),
            1
        ) as current_month_multiplier
    from {{ ref('int_date') }}
    group by 1
),

targets as (
    select
        unique_key,
        campaign_id,
        campaign_name,
        sqo_projection,
        cast(projection_month as date) as target_month
    from {{ ref('stg_google_sheets_deel__braze_campaign_sqo_projections') }}
),

ranges as (
    select
        campaign_id,
        campaign_name,
        min(target_month) as start_month,
        max(target_month) as end_month
    from targets
    group by all
),

spine as (
    select
        d.date_month,
        d.days_in_month,
        d.current_month_multiplier,
        r.campaign_id,
        r.campaign_name
    from date_base as d
        inner join ranges as r
            on d.date_month between r.start_month and r.end_month
),

target_daily as (
    select
        id.date as reporting_date,
        s.campaign_id,
        s.campaign_name,
        t.sqo_projection as sqo_target_monthly,
        t.sqo_projection / s.days_in_month as sqo_target_daily,
        s.days_in_month,
        s.current_month_multiplier
    from spine as s
        inner join {{ ref('int_date') }} as id
            on id.date between s.date_month and last_day(s.date_month)
        left join targets as t
            on
                s.campaign_id = t.campaign_id
                and s.date_month = t.target_month
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date','campaign_id']) }} as unique_key,
        reporting_date,
        campaign_id,
        campaign_name,
        coalesce(sqo_target_monthly, 0) as sqo_target_monthly,
        coalesce(sqo_target_daily, 0) as sqo_target_daily,
        days_in_month,
        current_month_multiplier
    from target_daily
)

select * from final
