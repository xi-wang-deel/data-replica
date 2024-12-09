-- eor_quote_automation_logs.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_science',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        id,
        public_id,
        client_profile_id,
        client_organization_id,
        eor_contract_id,

        -- Strings
        logs,
        job_scope,
        names,
        job_title,

        -- Numbers

        -- Booleans
        is_validation_passed,

        -- Timestamps
        saved_at,
        updated_at,
        created_at,
        expires_at,
        _fivetran_synced,
        _fivetran_deleted

        -- Semi-structured
    from {{ ref('stg_data_science_deel__eor_quote_automation_logs') }}
)

select *
from final
