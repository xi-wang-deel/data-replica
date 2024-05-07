-- int_payroll_event_steps_mapped.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payroll_event_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with payroll_event_steps as (
    select *
    from {{ ref('stg_deel_employment__payroll_event_steps') }}
),

payroll_event_with_steps as (
    select distinct payroll_event_id
    from payroll_event_steps
),

payroll_events as (
    select
        payroll_event_id,
        payroll_settings_id
    from {{ ref('stg_deel_employment__payroll_events') }}
),

payroll_settings as (
    select
        payroll_settings_id,
        experience_type
    from {{ ref('stg_deel_employment__payroll_settings') }}
),

payroll_submission as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_submitted_at,
        iff(max(created_at) = min(created_at), null, max(created_at)) as last_payroll_submitted_at
    from payroll_event_steps
    where action = 'SUBMIT_REPORT'
    group by 1
),

payroll_uploaded as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_prm_uploaded_at,
        iff(max(created_at) = min(created_at), null, max(created_at)) as last_payroll_prm_uploaded_at
    from payroll_event_steps
    where action = 'PUBLISH'
    group by 1
),

payroll_published as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_published_at,
        iff(max(created_at) = min(created_at), null, max(created_at)) as last_payroll_published_at
    from payroll_event_steps
    where action = 'APPROVE'
    group by 1
),

payroll_approval as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_approved_at,
        iff(max(created_at) = min(created_at), null, max(created_at)) as last_payroll_approved_at
    from payroll_event_steps
    where action in ('SELF_PAYMENT', 'DEEL_PAYMENT', 'CLIENT_APPROVE')
    group by 1
),

-- missing steps: payroll_funding, payment_receipt, payslips_published

final as (
    select
        -- IDs
        payroll_event_with_steps.payroll_event_id,

        -- Strings
        payroll_settings.experience_type,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        payroll_submission.first_payroll_submitted_at,
        payroll_submission.last_payroll_submitted_at,
        payroll_uploaded.first_payroll_prm_uploaded_at,
        payroll_uploaded.last_payroll_prm_uploaded_at,
        payroll_published.first_payroll_published_at,
        payroll_published.last_payroll_published_at,
        payroll_approval.first_payroll_approved_at,
        payroll_approval.last_payroll_approved_at

    from payroll_event_with_steps
        left join payroll_submission
            on payroll_event_with_steps.payroll_event_id = payroll_submission.payroll_event_id
        left join payroll_uploaded
            on payroll_event_with_steps.payroll_event_id = payroll_uploaded.payroll_event_id
        left join payroll_published
            on payroll_event_with_steps.payroll_event_id = payroll_published.payroll_event_id
        left join payroll_approval
            on payroll_event_with_steps.payroll_event_id = payroll_approval.payroll_event_id
        left join payroll_events
            on payroll_event_with_steps.payroll_event_id = payroll_events.payroll_event_id
        left join payroll_settings
            on payroll_events.payroll_settings_id = payroll_settings.payroll_settings_id
)

select *
from final
