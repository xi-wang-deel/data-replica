-- int_deel_it_org_deciles_by_booked_tcv

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with bookings as (

    /* Extract booking data and aggregate to monthly level for decile calculations */
    select
        organization_id,
        date_trunc('month', reporting_date) as date_month,
        reporting_quarter as date_quarter,
        tcv_gbp
    from {{ ref('int_deel_it_bookings') }}
    where organization_id is not null

),

calendar as (

    /* Get available months from calendar, filtering to relevant date range */
    select distinct date_month
    from {{ ref('int_deel_it_calender') }}
    where
        date_month < date_trunc('month', current_date())
        and date_month >= '2023-01-01'

),

orgs as (

    select distinct organization_id
    from bookings

),

spine as (

    select
        calendar.date_month,
        orgs.organization_id
    from calendar
        cross join orgs

),

all_time_bookings_by_org as (

    select
        organization_id,
        sum(tcv_gbp) as sum_tcv_gbp
    from bookings
    group by organization_id

),

all_time_tcv_deciles as (

    /* Calculate percentile thresholds for all-time TCV decile assignment */
    select
        organization_id,
        sum_tcv_gbp,
        percentile_disc(0.1) within group (order by sum_tcv_gbp) over () as decile_1,
        percentile_disc(0.2) within group (order by sum_tcv_gbp) over () as decile_2,
        percentile_disc(0.3) within group (order by sum_tcv_gbp) over () as decile_3,
        percentile_disc(0.4) within group (order by sum_tcv_gbp) over () as decile_4,
        percentile_disc(0.5) within group (order by sum_tcv_gbp) over () as decile_5,
        percentile_disc(0.6) within group (order by sum_tcv_gbp) over () as decile_6,
        percentile_disc(0.7) within group (order by sum_tcv_gbp) over () as decile_7,
        percentile_disc(0.8) within group (order by sum_tcv_gbp) over () as decile_8,
        percentile_disc(0.9) within group (order by sum_tcv_gbp) over () as decile_9,
        percentile_disc(1.0) within group (order by sum_tcv_gbp) over () as decile_10
    from all_time_bookings_by_org

),

all_time_org_deciles as (

    select
        organization_id,
        case
            when sum_tcv_gbp < decile_1 then 1
            when sum_tcv_gbp < decile_2 then 2
            when sum_tcv_gbp < decile_3 then 3
            when sum_tcv_gbp < decile_4 then 4
            when sum_tcv_gbp < decile_5 then 5
            when sum_tcv_gbp < decile_6 then 6
            when sum_tcv_gbp < decile_7 then 7
            when sum_tcv_gbp < decile_8 then 8
            when sum_tcv_gbp < decile_9 then 9
            when sum_tcv_gbp < decile_10 then 10
            when sum_tcv_gbp = decile_10 then 11
        end as org_decile_all_time
    from all_time_tcv_deciles

),

monthly_bookings_by_org as (

    select
        organization_id,
        date_month,
        sum(tcv_gbp) as sum_tcv_gbp
    from bookings
    group by
        organization_id,
        date_month

),

monthly_tcv_deciles as (

    select
        organization_id,
        date_month,
        sum_tcv_gbp,
        percentile_disc(0.1) within group (order by sum_tcv_gbp) over (partition by date_month) as decile_1,
        percentile_disc(0.2) within group (order by sum_tcv_gbp) over (partition by date_month) as decile_2,
        percentile_disc(0.3) within group (order by sum_tcv_gbp) over (partition by date_month) as decile_3,
        percentile_disc(0.4) within group (order by sum_tcv_gbp) over (partition by date_month) as decile_4,
        percentile_disc(0.5) within group (order by sum_tcv_gbp) over (partition by date_month) as decile_5,
        percentile_disc(0.6) within group (order by sum_tcv_gbp) over (partition by date_month) as decile_6,
        percentile_disc(0.7) within group (order by sum_tcv_gbp) over (partition by date_month) as decile_7,
        percentile_disc(0.8) within group (order by sum_tcv_gbp) over (partition by date_month) as decile_8,
        percentile_disc(0.9) within group (order by sum_tcv_gbp) over (partition by date_month) as decile_9,
        percentile_disc(1.0) within group (order by sum_tcv_gbp) over (partition by date_month) as decile_10
    from monthly_bookings_by_org

),

monthly_org_deciles as (

    select
        organization_id,
        date_month,
        case
            when sum_tcv_gbp < decile_1 then 1
            when sum_tcv_gbp < decile_2 then 2
            when sum_tcv_gbp < decile_3 then 3
            when sum_tcv_gbp < decile_4 then 4
            when sum_tcv_gbp < decile_5 then 5
            when sum_tcv_gbp < decile_6 then 6
            when sum_tcv_gbp < decile_7 then 7
            when sum_tcv_gbp < decile_8 then 8
            when sum_tcv_gbp < decile_9 then 9
            when sum_tcv_gbp < decile_10 then 10
            when sum_tcv_gbp = decile_10 then 11
        end as org_decile_monthly
    from monthly_tcv_deciles

),

org_deciles as (

    select
        {{ dbt_utils.generate_surrogate_key([
            'spine.organization_id',
            'spine.date_month'
        ]) }} as unique_key,
        spine.date_month,
        spine.organization_id,
        all_time_org_deciles.org_decile_all_time,
        monthly_org_deciles.org_decile_monthly
    from spine
        left join all_time_org_deciles
            on spine.organization_id = all_time_org_deciles.organization_id
        left join monthly_org_deciles
            on
                spine.organization_id = monthly_org_deciles.organization_id
                and spine.date_month = monthly_org_deciles.date_month

)

select * from org_deciles
