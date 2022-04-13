{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select
    screening_id,
    updated_by_user_id,
    entity_id,
    entity_type,
    status,
    type,
    parameters,
    response,
    coalesce(response['personalInfo']['firstName'], response['verification']['person']['firstName'], response['team']['name']) as first_name,
    coalesce(response['personalInfo']['lastName'], response['verification']['person']['lastName']) as last_name,
    is_manual_update,
    screening_at,
    expired_at,
    created_at,
    updated_at,
    case
        when datediff('day',screening_at,current_date()) > 30 then ' 30 days +'
        else to_char(screening_at,'yyyy-mm-dd')
    end as screening_date_category --Column for back-office cleanliness dashboard
from 
    {{ active_snapshot('screenings_snapshot') }}
