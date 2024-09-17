-- fact_payroll_calendar_change_log.sql

{{ config(
    materialized = 'table',
    unique_key = 'payroll_calendar_change_log_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        ccl.payroll_calendar_change_log_id,
        ccl.payroll_settings_id,
        ccl.uploader_id,
        ps.payroll_legal_entity_id,

        -- Strings
        ccl.tax_year,
        ps.experience_type,
        ps.payroll_settings_name,
        user.email as uploader_email,

        -- Numerics
        -- Booleans
        ps.has_embedded_payroll_enabled,
        ps.is_soft_gp_enabled,
        ps.is_payroll_entity_setting_active,

        -- Dates
        -- Timestamps
        ccl.calendar_uploaded_at

    from {{ ref('stg_deel_employment__payroll_calendar_change_log') }} as ccl
        inner join {{ ref('stg_deel_employment__payroll_settings') }} as ps
            on ccl.payroll_settings_id = ps.payroll_settings_id
        left join {{ ref('stg_deel_public__users') }} as user
            on ccl.uploader_id = user.user_id
)

select *
from final
