{{config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "test",
)}}

select
    'ONLY FOR TEST!!' Note,
    ID, 
    count(*) ID_cnt 
from 
    {{ source('postgres_rds_public', 'profile') }}
group by 
    ID