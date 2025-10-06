-- fact_screenings.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        screening_id,
        updated_by_user_id,
        entity_id,
        entity_type,
        status,
        type,
        rejected_internal_reason,
        attempts,
        submission_number,
        to_varchar(response) as response,
        (response[0].confidence_score * 100)::integer as confidence_score_dimension,
        coalesce(
            response['personalInfo']['firstName']::varchar,
            response['verification']['person']['firstName']::varchar,
            response['team']['name']::varchar
        ) as first_name,
        coalesce(response['personalInfo']['lastName']::varchar, response['verification']['person']['lastName']::varchar) as last_name,
        response['reason']::varchar as blocked_reason,
        is_manual_update,
        screening_at,
        expired_at,
        created_at,
        updated_at,
        case
            when datediff('day', screening_at, current_date()) > 30 then ' 30 days +'
            else to_char(screening_at, 'yyyy-mm-dd')
        end as screening_date_category --Column for back-office cleanliness dashboard
    from
        {{ ref('stg_deel_public__screenings') }}
)

select *
from final
