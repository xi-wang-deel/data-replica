{{config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB')
)}}

select 
    Type, 
    count(*) Type_cnt 
from 
    public_revenue.revenue_merge
group by 
    type