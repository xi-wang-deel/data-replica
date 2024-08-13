-- dim_shareholders

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with final as (
    select
        s.shareholder_id,
        s.identity_profile_id,
        s.type,
        s.kyc_status,
        s.is_verified,
        s.is_blocked,
        p.created_at as profile_created_at
    from
        {{ ref('stg_deel_public__shareholders') }} as s
        left join {{ ref('stg_deel_public__profile') }} as p
            on s.identity_profile_id = p.profile_id
)

select *
from final
