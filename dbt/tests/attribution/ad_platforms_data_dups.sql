{{config(
    tags = ["attribution_model"]
)}}

select
    day,
    campaign_name,
    channel,
    count(*) as occurences
from {{ ref('stg_paid_campaign_day_aggr') }}
where day = current_date
group by 1,2,3
having occurences > 1
order by 1 desc