{{config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB')
)}}

select
    'ONLY FOR TESTS' Note,
    Type, 
    count(*) Type_cnt 
from 
    public_revenue.revenue_merge
group by 
    type