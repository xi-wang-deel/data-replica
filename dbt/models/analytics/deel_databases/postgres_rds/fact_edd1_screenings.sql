{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select
    screening_id,
    profile_id,
    status,
    company_linkedin_url,
    personal_linkedin_url,
    creator_id,
    company_website_url,
    comment,
    created_at,
    updated_at
from 
    {{ ref('edd1_screenings_snapshot') }}
where dbt_valid_to is null
    and _fivetran_deleted = false