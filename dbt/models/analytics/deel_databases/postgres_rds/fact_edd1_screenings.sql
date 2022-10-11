{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select
    es.screening_id,
    es.profile_id,
    dp.last_organization_id,
    es.status,
    es.company_linkedin_url,
    es.personal_linkedin_url,
    es.creator_id,
    es.company_website_url,
    es.comment,
    es.created_at,
    es.updated_at,
    row_number() over (partition by dp.last_organization_id order by es.created_at asc) as screening_number_per_organization,
    case when screening_number_per_organization > 1 then date_trunc(day,es.created_at)::date end as date_of_screening
from 
    {{ ref('edd1_screenings_snapshot') }} es
left join {{ ref('dim_profile') }} dp on dp.profile_id = es.profile_id
where es.dbt_valid_to is null
    and es._fivetran_deleted = false