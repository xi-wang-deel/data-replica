-- amplitude_user_properties.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'amplitude',
    tags = ['daily']
) }}

with users as (
    select *
    from {{ ref('dim_user') }}
),

final as (
    select
        users.user_id::varchar as user_id,
        object_construct('hashed_email', sha2_binary(normalized_email,256)) as user_properties
    from
        users
)

select * from final