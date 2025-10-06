-- stg_ashby_deel__process_user_roles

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
        {{ dbt_utils.generate_surrogate_key(['user_id','process_id','process_role_type_id'] ) }} as unique_key,

        -- IDs
        user_id,
        process_id,
        organization_id,
        process_role_type_id

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('shares', 'process_user_roles') }}
)

select *
from final
