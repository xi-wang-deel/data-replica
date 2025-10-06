-- fact_payout_request_changelogs

{{ config(
    materialized = 'view',
    unique_key = 'payout_request_changelogs_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        payout_request_changelogs_id,
        payout_request_id,
        user_id,

        -- Strings
        action,
        user_email,

        -- Numerics

        -- Booleans
        is_prm,
        is_cfm,

        -- Dates

        -- Timestamps
        payout_request_action_created_at,
        payout_request_action_deleted_at

    from {{ ref('int_payout_request_changelogs_enriched') }}
)

select *
from final
