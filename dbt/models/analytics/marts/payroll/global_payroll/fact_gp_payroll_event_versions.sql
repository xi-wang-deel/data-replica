-- fact_gp_payroll_event_versions.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        pev.unique_key,
        pev.payroll_event_id,
        pev.submitted_by,
        pev.approved_by,
        pev.rejected_by,
        pev.published_by,

        -- Strings
        pev.status,
        pev.rejection_reason,
        submitter.email as submitter_email,
        approver.email as approver_email,
        rejector.email as rejector_email,
        publisher.email as publisher_email,

        -- Numerics
        pev.version,

        -- Booleans

        -- Dates

        -- Timestamps
        pev.submitted_at,
        pev.approved_at,
        pev.rejected_at,
        pev.published_at

    from {{ ref('stg_deel_employment__payroll_event_versions') }} as pev
        left join {{ ref('stg_deel_public__users') }} as submitter
            on pev.submitted_by = submitter.user_id
        left join {{ ref('stg_deel_public__users') }} as approver
            on pev.approved_by = approver.user_id
        left join {{ ref('stg_deel_public__users') }} as rejector
            on pev.rejected_by = rejector.user_id
        left join {{ ref('stg_deel_public__users') }} as publisher
            on pev.published_by = publisher.user_id
)

select *
from final
