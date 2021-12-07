{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
)}}

select
    screening_id,
    updated_by_user_id,
    entity_id,
    entity_type,
    status,
    type,
    parameters,
    response,
    is_manual_update,
    screening_at,
    expired_at,
    created_at,
    updated_at,
    case
        when datediff('day',created_at,current_date()) > 30 then ' 30 days +'
        else to_char(created_at,'yyyy-mm-dd')
    end as created_date_category --Column for back-office cleanliness dashboard
from 
    {{ active_snapshot('screenings_snapshot') }}
