-- dim_admin_profiles.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['bi_daily']
) }}

with final as (

    select
        admin_profile_id,
        user_id,

        admin_profile_full_name,
        admin_profile_email,

        created_at,
        updated_at

    from {{ ref('stg_deel_public__admin_profile') }}
    where is_admin_profile_active = true -- always true

)

select *
from final
