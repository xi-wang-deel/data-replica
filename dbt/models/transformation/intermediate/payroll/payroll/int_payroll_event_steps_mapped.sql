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

payroll_submission as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_submitted_at,
        max(created_at) as last_payroll_submitted_at
    from payroll_event_steps
    where action in ('SUBMIT_REPORT', 'PAYROLL_SUBMISSION_CLIENT_APPROVE')
    group by 1
),

payroll_uploaded as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_prm_uploaded_at,
        max(created_at) as last_payroll_prm_uploaded_at
    from payroll_event_steps
    where action in ('PUBLISH', 'PREPARE_PAYROLL')
    group by 1
),

payroll_published as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_published_at,
        max(created_at) as last_payroll_published_at
    from payroll_event_steps
    where action in ('PUBLISH_TO_CLIENT', 'APPROVE', 'PUBLISH_SKIP_APPROVAL_DEEL_PAYMENT', 'PUBLISH_SKIP_APPROVAL_SELF_PAYMENT')
    group by 1
),

/*
    PUBLISH_SKIP_APPROVAL_DEEL_PAYMENT and PUBLISH_SKIP_APPROVAL_SELF_PAYMENT actions are duplicated since
        the payroll approval and payroll publishing date is the same for this cycles
 */
payroll_approval as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_approved_at,
        max(created_at) as last_payroll_approved_at
    from payroll_event_steps
    where action in ('SELF_PAYMENT', 'DEEL_PAYMENT', 'CLIENT_APPROVE', 'PUBLISH_SKIP_APPROVAL_DEEL_PAYMENT', 'PUBLISH_SKIP_APPROVAL_SELF_PAYMENT')
    group by 1
),

payroll_mark_paid as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_mark_paid_at,
        max(created_at) as last_payroll_mark_paid_at
    from payroll_event_steps
    where action in ('MARK_PAID', 'MARK_PAID_BY_CLIENT')

    group by 1
),

payroll_mark_completed as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_mark_completed_at,
        max(created_at) as last_payroll_mark_completed_at
    from payroll_event_steps
    where action in ('MARK_COMPLETED')
    group by 1
),

payroll_reverted as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_reverted_at,
        max(created_at) as last_payroll_reverted_at
    from payroll_event_steps
    where action = ('REVERT')
    group by 1
),

payroll_rejected as (
    select
        payroll_event_id,
        min(created_at) as first_payroll_rejected_at,
        max(created_at) as last_payroll_rejected_at
    from payroll_event_steps
    where action = ('REJECT')
    group by 1
),

final as (
    select
        -- IDs
        payroll_event_with_steps.payroll_event_id,

        -- Strings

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
        payroll_approval.last_payroll_approved_at,
        payroll_mark_paid.first_payroll_mark_paid_at,
        payroll_mark_paid.last_payroll_mark_paid_at,
        payroll_mark_completed.first_payroll_mark_completed_at,
        payroll_mark_completed.last_payroll_mark_completed_at,
        payroll_reverted.first_payroll_reverted_at,
        payroll_reverted.last_payroll_reverted_at,
        payroll_rejected.first_payroll_rejected_at,
        payroll_rejected.last_payroll_rejected_at

    from payroll_event_with_steps
        left join payroll_submission
            on payroll_event_with_steps.payroll_event_id = payroll_submission.payroll_event_id
        left join payroll_uploaded
            on payroll_event_with_steps.payroll_event_id = payroll_uploaded.payroll_event_id
        left join payroll_published
            on payroll_event_with_steps.payroll_event_id = payroll_published.payroll_event_id
        left join payroll_approval
            on payroll_event_with_steps.payroll_event_id = payroll_approval.payroll_event_id
        left join payroll_mark_completed
            on payroll_event_with_steps.payroll_event_id = payroll_mark_completed.payroll_event_id
        left join payroll_mark_paid
            on payroll_event_with_steps.payroll_event_id = payroll_mark_paid.payroll_event_id
        left join payroll_reverted
            on payroll_event_with_steps.payroll_event_id = payroll_reverted.payroll_event_id
        left join payroll_rejected
            on payroll_event_with_steps.payroll_event_id = payroll_rejected.payroll_event_id
)

select *
from final
