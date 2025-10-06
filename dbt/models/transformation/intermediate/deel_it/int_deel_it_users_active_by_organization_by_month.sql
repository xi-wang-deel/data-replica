-- int_deel_it_users_active_by_organization_by_month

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
        date_month
    from {{ ref('int_deel_it_calender') }}
    where is_last_day_of_month

),

users as (

    select
        user_id,
        organization_id,
        organization_name,
        country_code,
        country_name,
        region,
        is_core,
        created_date,
        offboarded_date
    from {{ ref('int_deel_it_users') }}

),

user_counts as (

    select
        calendar.date_day,
        users.organization_id,
        users.organization_name,
        users.country_code,
        users.country_name,
        users.region,
        users.is_core,
        count(*) as count_users
    from users
        inner join calendar
            on
                users.created_date <= calendar.date_day
                and (users.offboarded_date >= calendar.date_day or users.offboarded_date is null)
    group by
        calendar.date_day,
        users.organization_id,
        users.organization_name,
        users.country_code,
        users.country_name,
        users.region,
        users.is_core

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['date_day', 'organization_id','country_code']) }} as unique_key,
        date_day,
        organization_id,
        organization_name,
        country_code,
        country_name,
        region,
        is_core,
        count_users
    from user_counts
    where date_day <= last_day(current_date(), 'MONTH')

)

select * from final
