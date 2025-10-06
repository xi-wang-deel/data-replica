-- base_eor_employee_onboarding_logs.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with logs as (
    select distinct
        sl.onboarding_flow_id,
        prev_os.name as previous_status,
        prev_os.status_id as previous_id,
        next_os.name as next_status,
        next_os.status_id as next_id,
        f.created_at as onboarding_created_at,
        sl.actioner_user_id,
        u.email as actioner_email,
        case when prev_os.status_id = 1 then f.created_at else slp.created_at end as previous_status_timestamp,
        sl.created_at as next_status_timestamp,
        datediff(minutes, previous_status_timestamp, next_status_timestamp) as duration_in_minutes,
        round(datediff(minutes, previous_status_timestamp, next_status_timestamp) / 60, 2) as duration_in_hours
    from
        {{ ref('stg_deel_public__eor_employee_onboarding_state_logs') }} as sl
        left join {{ ref('stg_deel_public__eor_employee_onboarding_flows') }} as f
            on sl.onboarding_flow_id = f.onboarding_id
        left join {{ ref('stg_deel_public__eor_employee_onboarding_statuses') }} as prev_os
            on sl.previous_status_id = prev_os.status_id
        left join {{ ref('stg_deel_public__eor_employee_onboarding_statuses') }} as next_os
            on sl.next_status_id = next_os.status_id
        left join {{ ref('stg_deel_public__eor_employee_onboarding_state_logs') }} as slp
            on
                sl.previous_status_id = slp.next_status_id
                and sl.onboarding_flow_id = slp.onboarding_flow_id
                and sl.created_at > slp.created_at
        left join {{ ref('stg_deel_public__users') }} as u on sl.actioner_user_id = u.user_id
    qualify max(slp.created_at)
        over (partition by sl.onboarding_flow_id, slp.next_status_id order by sl.created_at)
    =
    slp.created_at
    or slp.created_at is null
),

logs_onboarding as (
    select *
    from logs
    where onboarding_created_at > '2022-08-27' -- date when logs started to be collected
),

logs_active as (
    select *
    from logs
),

merged as (
    select
        onboarding_flow_id,
        previous_status,
        previous_id,
        previous_status_timestamp,
        next_status,
        next_id,
        next_status_timestamp,
        actioner_user_id,
        actioner_email,
        duration_in_minutes,
        duration_in_hours,
        case
            when previous_id = 1 and next_id = 2 then 'Employee clicked activation link in welcome email'

            when previous_id = 1 and next_id = 7 then 'Not Started -> Cencelled'
            when previous_id = 2 and next_id = 7 then 'Onboarding -> Cancelled'
            when previous_id = 3 and next_id = 7 then 'AwaitingEACounterSign -> Cancelled'

            when previous_id = 28 and next_id = 29 then 'Employee provided additional details - 1st attempt'
            when previous_id = 30 and next_id = 29 then 'Employee provided additional details - next attempts'

            when previous_id = 39 and next_id = 40 then 'Employee provided bank details' -- It triggers other changes from onboarding -> AwaitingEACounterSign.BankDetails.BankDetailsSubmitted

            when previous_id = 21 and next_id = 22 then 'Employee provided payroll compliance details - 1st attempt'
            when previous_id = 21 and next_id = 24 then 'Payroll compliance details - auto approved'
            when previous_id = 23 and next_id = 22 then 'Employee provided payroll compliance details - next attempts'

            when previous_id = 12 and next_id = 13 then 'Employee provided work eligibility details - 1st attempt'
            when previous_id = 15 and next_id = 13 then 'Employee provided work eligibility details - next attempts'

            when previous_id = 17 and next_id = 18 then 'Employee provided compliance docs details - 1st attempt'
            when previous_id = 19 and next_id = 18 then 'Employee provided compliance docs details - next attempts'

            when previous_id = 29 and next_id = 32 then 'EX reviewed and approved additional details'
            when previous_id = 29 and next_id = 30 then 'EX reviewed and rejected additional details'

            when previous_id = 22 and next_id = 24 then 'EX reviewed and approved Payroll and compliance details'
            when previous_id = 22 and next_id = 23 then 'EX reviewed and rejected Payroll and compliance details'

            when previous_id = 13 and next_id = 16 then 'EX reviewed and approved Work Eligibility'
            when previous_id = 13 and next_id = 15 then 'EX reviewed and rejected Work Eligibility'
            when previous_id = 13 and next_id = 14 then 'Work Eligibility put on-hold'

            when previous_id = 14 and next_id = 16 then 'EX reviewed and approved Work Eligibility after on-hold'
            when previous_id = 13 and next_id = 12 then 'Work eligibility - waiting for another submit'

            when previous_id = 18 and next_id = 20 then 'EX reviewed and approved Compliance Docs'
            when previous_id = 18 and next_id = 19 then 'EX reviewed and rejected Compliance Docs'

            when previous_id = 18 and next_id = 17 then 'EX reviewed Compliance Docs and needs additional employee submit'
            when previous_id = 32 and next_id = 33 then 'EX Sends EA'

            when previous_id = 32 and next_id = 35 then 'Awaiting to send EA -> Onboarding paused'
            when previous_id = 35 and next_id = 32 then 'Onboarding paused -> Awaiting to send EA'

            when previous_id = 33 and next_id = 27 then 'Employee signed EA'
            when previous_id = 33 and next_id = 35 then 'Awaiting employee signature -> Onboarding paused'
            when previous_id = 27 and next_id = 35 then 'Onboarding completed -> Onboarding paused'
            when previous_id = 41 and next_id = 42 then 'Deposit marked as paid'
            when previous_id = 2 and next_id = 3 then 'Employee signed EA / All docs reviewed and approved - Awaiting EA Countersign'
            when previous_id = 3 and next_id = 5 then 'Countersigned - Onboarded'
            when previous_id = 3 and next_id = 6 then 'Countersigned - Active'
            when previous_id = 5 and next_id = 6 then 'Onboarded -> Active'
            when previous_id = 3 and next_id = 35 then 'Awaiting EA countersign -> Onboarding paused'
            when previous_id = 3 and next_id = 4 then 'Countersigned - Post Onboarding Started'
            when previous_id = 4 and next_id = 5 then 'Post Onboarding Started -> Employee is onboarded'
        end as event_name,
        case
            when
                event_name in ('Employee provided additional details - 1st attempt', 'Employee provided additional details - next attempts')
                then 'Employee provided additional details'
            when
                event_name in (
                    'Employee provided payroll compliance details - 1st attempt', 'Employee provided payroll compliance details - next attempts'
                )
                then 'Employee provided payroll compliance details'
            when
                event_name in (
                    'Employee provided work eligibility details - 1st attempt', 'Employee provided work eligibility details - next attempts'
                )
                then 'Employee provided work eligibility details'
            when
                event_name in ('Employee provided compliance docs details - 1st attempt', 'Employee provided compliance docs details - next attempts')
                then 'Employee provided compliance docs details'
            when
                event_name in ('EX reviewed and approved additional details')
                then 'EX reviewed and approved additional details - awaiting to send EA'
        end as hrx_actionable_event_name,
        case
            when
                event_name in (
                    'Employee provided payroll compliance details - 1st attempt',
                    'Employee provided payroll compliance details - next attempts',
                    'EX reviewed and approved Payroll and compliance details'
                )
                then 'PAYROLL_AND_COMPLIANCE_INFO'
            when
                event_name in (
                    'Employee provided compliance docs details - 1st attempt',
                    'Employee provided compliance docs details - next attempts',
                    'EX reviewed and approved Compliance Docs, EX reviewed and rejected Compliance Docs',
                    'EX reviewed Compliance Docs and needs additional employee submit'
                )
                then 'COMPLIANCE_DOCS'
            when
                event_name in (
                    'Employee provided additional details - 1st attempt',
                    'Employee provided additional details - next attempts',
                    'EX reviewed and approved additional details',
                    'EX reviewed and rejected additional details'
                )
                then ''
            when event_name in ('EX Sends EA') then 'SIGN_YOUR_CONTRACT'
            when
                event_name in ('Countersigned - Onboarded', 'Countersigned - Active', 'Countersigned - Post Onboarding Started')
                then 'ONBOARDING_COMPLETED'
        end as profile_events_category,
        case
            when
                event_name in (
                    'Employee provided payroll compliance details - 1st attempt',
                    'Employee provided payroll compliance details - next attempts',
                    'EX reviewed and approved Payroll and compliance details'
                )
                then 'Add banking details for payroll'
            when
                event_name in (
                    'Employee provided compliance docs details - 1st attempt',
                    'Employee provided compliance docs details - next attempts',
                    'EX reviewed and approved Compliance Docs, EX reviewed and rejected Compliance Docs',
                    'EX reviewed Compliance Docs and needs additional employee submit'
                )
                then 'Upload required compliance documents'
            when
                event_name in (
                    'Employee provided additional details - 1st attempt',
                    'Employee provided additional details - next attempts',
                    'EX reviewed and approved additional details',
                    'EX reviewed and rejected additional details'
                )
                then 'Submit additional details for employee agreement'
            when event_name in ('EX Sends EA') then 'Sign your employment agreement'
            when
                event_name in ('Countersigned - Onboarded', 'Countersigned - Active', 'Countersigned - Post Onboarding Started')
                then 'Employee agreement countersigned - employee onboarded'
        end as onboarding_checklist_category
        --iff(row_number() over(partition by onboarding_flow_id, event_name order by next_status_timestamp desc) = 1, true, false) as is_most_recent_event_type
    from
        logs_onboarding
    where event_name is not null

    union all

    select
        onboarding_flow_id,
        previous_status,
        previous_id,
        previous_status_timestamp,
        next_status,
        next_id,
        next_status_timestamp,
        actioner_user_id,
        actioner_email,
        duration_in_minutes,
        duration_in_hours,
        case
            when previous_id = 4 and next_id = 148 then 'Active - compliance docs - awaiting review'
            when previous_id = 148 and next_id = 149 then 'Active - compliance docs rejected'
            when previous_id = 148 and next_id = 150 then 'Active - compliance docs approved'
            when previous_id = 150 and next_id = 148 then 'Active - compliance docs - awaiting review'
            when previous_id = 4 and next_id = 153 then 'Active - employment info updated - awaiting review'
            when previous_id = 153 and next_id = 154 then 'Active - employment info rejected'
            when previous_id = 153 and next_id = 155 then 'Active - employment info approved'
            when previous_id = 154 and next_id = 153 then 'Active - employment info rejected'
            when previous_id = 4 and next_id = 156 then 'Active - payroll info updated - awaiting review'
            when previous_id = 156 and next_id = 157 then 'Active - payroll info rejected'
            when previous_id = 156 and next_id = 158 then 'Active - payroll info approved'
            when previous_id = 157 and next_id = 156 then 'Active - payroll info updated - awaiting review'
            when previous_id = 4 and next_id = 192 then 'Active - missing onboarding data provided - awaiting review'
            when previous_id = 192 and next_id = 193 then 'Active - missing onboarding data rejected'
            when previous_id = 192 and next_id = 194 then 'Active - missing onboarding data approved'
            when previous_id = 193 and next_id = 192 then 'Active - missing onboarding data provided - awaiting review'
        end as event_name,
        case
            when
                event_name in (
                    'Active - compliance docs - awaiting review',
                    'Active - employment info updated - awaiting review',
                    'Active - payroll info updated - awaiting review',
                    'Active - missing onboarding data provided - awaiting review'
                )
                then event_name
        end as hrx_actionable_event_name,
        null as profile_events_category,
        null as onboarding_checklist_category
        --iff(row_number() over(partition by onboarding_flow_id, event_name order by next_status_timestamp desc) = 1, true, false) as is_most_recent_event_type
    from
        logs_active
    where event_name is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['onboarding_flow_id', 'previous_id', 'next_id', 'next_status_timestamp']) }} as unique_key,
        onboarding_flow_id,
        previous_status,
        previous_id,
        previous_status_timestamp,
        next_status,
        next_id,
        next_status_timestamp,
        actioner_user_id,
        actioner_email,
        duration_in_minutes,
        duration_in_hours,
        event_name,
        hrx_actionable_event_name,
        profile_events_category,
        onboarding_checklist_category,
        iff(row_number() over (partition by onboarding_flow_id, event_name order by next_status_timestamp desc) = 1, true, false)
            as is_most_recent_event_type
    from merged
)

select *
from final
