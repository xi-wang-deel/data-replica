-- dim_payroll_calendar_change_requests.sql

{{ config(
    materialized = 'view',
    unique_key = 'payroll_calendar_change_request_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        payroll_calendar_change_request_id,
        organization_id,
        legal_entity_id,
        payroll_settings_id,
        requested_by_user_id,

        -- Strings
        request_review_status,

        -- Numerics
        version,
        tax_year,

        -- Booleans
        is_super_user,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_public__payroll_calendar_change_requests') }}
)

select *
from final
