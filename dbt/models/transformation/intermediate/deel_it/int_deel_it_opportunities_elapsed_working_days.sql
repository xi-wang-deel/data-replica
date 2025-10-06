-- int_deel_it_opportunities_elapsed_working_days

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with calendar as (

    select
        date_day,
        idx_week_days
    from {{ ref('int_deel_it_calender') }}

),

raw_opportunities as (

    select
        id as opportunity_id,
        created_date,
        close_date
    from {{ ref('stg_hofy_s3__salesforce_opportunities') }}
    where
        not is_deleted
        and created_date is not null
        and close_date is not null

),

opportunities_with_working_days as (

    select
        raw_opportunities.opportunity_id,
        raw_opportunities.created_date,
        raw_opportunities.close_date,
        (
            calendar_right.idx_week_days
            - calendar_left.idx_week_days
        ) as elapsed_working_days_to_close
    from raw_opportunities
        inner join calendar as calendar_left
            on calendar_left.date_day = cast(raw_opportunities.created_date as date)
        inner join calendar as calendar_right
            on calendar_right.date_day = cast(raw_opportunities.close_date as date)

),

final as (

    select
        opportunity_id,
        created_date,
        close_date,
        elapsed_working_days_to_close
    from opportunities_with_working_days

)

select * from final
