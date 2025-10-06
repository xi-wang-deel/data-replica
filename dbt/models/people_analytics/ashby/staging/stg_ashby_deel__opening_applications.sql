-- stg_ashby_deel__opening_applications.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people','ashby']
  )
}}

with final as (
    select
        -- IDs
        organization_id,
        opening_id,
        application_id,
        opening_applications_id,

        -- Strings
        opening_applications_type,

        -- Timestamps
        opening_applications_created_at,
        opening_applications_updated_at,
        ___extracted_at

    from
        {{ source('shares', 'opening_applications') }}
)

select *
from final
