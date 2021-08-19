{{config(
    database = env_var('SF_ANA_DB')
)}}

select 
    Type, 
    count(*) Type_cnt 
from 
    public_revenue.revenue_merge
group by 
    type