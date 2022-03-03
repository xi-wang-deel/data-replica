{{ config(
    tags = ["revenue"]
) }}

select
    dd.date_time,
    cpms.region,
    cpms.segment,
    cpms.window_days_from,
    count(*) as cnt
from {{ ref('dim_date') }} as dd
left join {{ source('google_sheets', 'credit_period_multipliers') }} as cpms
    on dd.date_time >= cpms.valid_from and dd.date_time < cpms.valid_to
group by 1,2,3,4
having cnt > 1