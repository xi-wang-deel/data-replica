-- braze_users_contracts.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily']
) }}

with final as (
    select
        worker_profile_id as contractor_profile_id,
        count(*) as num_active_contracts
    from
        {{ ref('int_contracts') }}
    where
        is_active_now
    group by 1
    having num_active_contracts > 0
)

select * from final
