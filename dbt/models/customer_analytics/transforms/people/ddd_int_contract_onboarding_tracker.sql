-- ddd_int_contract_onboarding_tracker.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_people',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with first_onboarding_deadlines as (

    select
        contract_id,
        min(deadline) as first_onboarding_deadline
    from {{ ref('stg_deel_public_stream__employee_onboarding_steps_live') }}
    where deadline is not null
    group by 1

),

withdrawal_transactions as (

    select distinct contract_id
    from {{ ref('stg_deel_public_stream__transaction_live') }}
    where
        transaction_type = 'pay_out'
        and deleted_at is null

),

peo_invitations as (

    -- This logic is used to achieve parity with Onboarding Tracker Report.
    -- However, "enhanced" logic is available in int_contract_email_invitations.

    select
        contract_id,
        min(created_at) as invite_sent_at
    from {{ ref('stg_deel_public_stream__contractevents_live') }}
    where
        type = 'EMAIL_SENT'
        and (
            payload_type = 'PEO_EMPLOYEE_SIGNUP_INVITATION'
            or (
                payload_type = 'PEO_GENERAL_ONBOARDING'
                and payload['emailType']::string = 'peo_employee_signup_reminder'
            )
        )
    group by 1

),

hris_invitations as (

    -- This logic is lifted from int_contract_email_invitations.
    -- The Onboarding Tracker report actually pulls from public.hris_direct_employee_invitations, but it should be a rare edge-case that these don't match

    select
        c.contract_id,
        min(emp.invitation_send_at) as invite_sent_at
    from {{ ref('stg_deel_public_stream__hris_employments') }} as emp
        left join {{ ref('stg_deel_public_stream__hris_profiles') }} as p
            on emp.hris_profile_id = p.hris_profile_id
        left join {{ ref('stg_deel_public_stream__contract') }} as c
            on emp.contract_oid = c.contract_oid
    where
        c.contract_type_main = 'hris'
        and emp.invitation_send_at is not null
    group by 1

),

other_invitations as (

    select
        contract_id,
        min(created_at) as invite_sent_at
    from {{ ref('stg_deel_public_stream__contractevents_live') }}
    where type = 'EMAIL_SENT'
    group by 1

),

onboarding_reminders as (

    select
        contract_id,
        count(*) as number_of_onboarding_reminders_sent
    from {{ ref('stg_deel_public_stream__contractevents_live') }}
    where
        type = 'EMAIL_SENT'
        and payload_type in (
            'TRACKER_REMINDER_SENT',
            'BULK_REMINDER_ONBOARDING'
        )
    group by 1

),

background_checks as (

    select *
    from {{ ref('stg_deel_verifications_stream__background_checks') }}
    qualify row_number() over (partition by contract_oid order by updated_at desc) = 1

),

final as (

    select
        c.contract_id,
        case
            when bg.status is null then 'NOT_REQUESTED'
            when bg.status in (
                'REQUESTED',
                'WAITING_CONTRACTOR_SIGNATURE',
                'DRAFT',
                'READY_TO_BE_REQUESTED'
            ) then 'REQUESTED'
            when (bg.status in ('IN_PROGRESS')) then 'IN_PROGRESS'
            when (bg.status in ('COMPLETE')) then 'COMPLETED'
            when (bg.status in ('CANCELLED')) then 'CANCELED'
        end as background_check_status,
        d.first_onboarding_deadline,
        w.contract_id is not null as has_performed_withdrawal,
        case -- Follow conventions used in Onboarding Tracker report
            when c.contract_type_main = 'peo' then pi.invite_sent_at
            when c.contract_type_main = 'hris' then coalesce(hi.invite_sent_at, oi.invite_sent_at)
            else oi.invite_sent_at
        end as invite_sent_at,
        onbr.number_of_onboarding_reminders_sent
    from {{ ref('stg_deel_public_stream__contract') }} as c
        left join first_onboarding_deadlines as d
            on c.contract_id = d.contract_id
        left join withdrawal_transactions as w
            on c.contract_id = w.contract_id
        left join peo_invitations as pi
            on c.contract_id = pi.contract_id
        left join hris_invitations as hi
            on c.contract_id = hi.contract_id
        left join other_invitations as oi
            on c.contract_id = oi.contract_id
        left join onboarding_reminders as onbr
            on c.contract_id = onbr.contract_id
        left join background_checks as bg
            on c.contract_oid = bg.contract_oid


)

select *
from final
