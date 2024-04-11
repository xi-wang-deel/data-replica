with monthly_users as (

    select
        date_trunc(month,date_day) as month,
        user_id,


    from {{ ref('fact_deel_ai_users_activity') }}
    where is_active_today
    group by 1,2
    ),

if_next_month_active as (

    select
        month,
        user_id,
        lead(month) over (partition by user_id order by month) as next_active_month,
        iff(dateadd(month,1,month) = next_active_month, 1, 0) as is_active_next_month,
        iff(is_active_next_month)

    from monthly_users

    )

select
    *

from if_next_month_active


