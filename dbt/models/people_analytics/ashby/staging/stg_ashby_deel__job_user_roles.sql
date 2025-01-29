-- stg_ashby_deel__job_user_roles

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people', 'ashby']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        user_id,
        process_role_type_id,
        organization_id,
        job_id

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('shares', 'job_user_roles') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['process_role_type_id', 'user_id', 'job_id']) }} as unique_key,
    *
from final
