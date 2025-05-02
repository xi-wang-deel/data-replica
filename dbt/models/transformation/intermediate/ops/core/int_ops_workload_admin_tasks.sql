-- int_ops_workload_admin_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with int_eor_contracts as (
    select *
    from {{ ref('int_eor_contracts') }}
    where
        is_probable_fake_quote = false
        and is_duplicate = false
        and eor_type in ('deel', 'affiliate')
),

mobility_tasks as (
    select
        case_id::string as task_id,
        'case_id' as task_id_type,
        'Immigration & Mobility' as team,
        team as operational_unit,
        iff(is_application_case, 'visa', 'non-visa') as task_type,
        null as task_subtype,
        created_at as started_at,
        completed_at,
        datediff(hour, created_at, completed_at) as duration_hours
    from {{ ref('int_mobility_cases') }}
    where
        organization_id != '34305' -- not Deel QA
        and case_migration_status = 'original'
),

hrx_onboarding_tasks as (
    select
        eor_contract_id::string as task_id,
        'eor_contract_id' as task_id_type,
        'HR Experience' as team,
        team as operational_unit,
        'onboarding' as task_type,
        null as task_subtype,
        client_signed_at as started_at,
        eor_signed_ea_at as completed_at,
        datediff(hour, client_signed_at, eor_signed_ea_at) as duration_hours
    from int_eor_contracts
    where client_signed_at is not null
),

hrx_offboarding_tasks as (
    select
        t.termination_id::string as task_id,
        'termination_id' as task_id_type,
        'HR Experience' as team,
        team as operational_unit,
        'offboarding' as task_type,
        t.type as task_subtype,
        t.created_at as started_at,
        t.end_date as completed_at,
        iff(t.end_date is null, null, t.employee_experience_processing_time_hours) as duration_hours
    from {{ ref('int_eor_termination_flows') }} as t
        inner join int_eor_contracts as e -- inner join to filter out fake quotes and duplicates
            on t.eor_contract_id = e.eor_contract_id
),

hrx_amendment_tasks as (
    select
        s.eor_sow_id::string as task_id,
        'eor_sow_id' as task_id_type,
        'HR Experience' as team,
        team as operational_unit,
        'amendment' as task_type,
        null as task_subtype,
        s.created_at as started_at,
        s.eor_client_signed_at as completed_at,
        iff(s.eor_client_signed_at is null, null, s.total_processing_time_hours) as duration_hours
    from {{ ref('int_eor_sow') }} as s
        inner join int_eor_contracts as e -- inner join to filter out fake quotes and duplicates
            on s.eor_contract_id = e.eor_contract_id
    where s.is_initial = false
),

payment_ops_events as (
    select
        profile_event_id::string as task_id,
        'profile_event_id' as task_id_type,
        'Payment Operations' as team,
        team as operational_unit,
        type as task_type,
        null as task_subtype,
        created_at as started_at,
        created_at as completed_at, --using this as a proxy until we configure out an actual completed timestamp
        datediff(hour, created_at, completed_at) as duration_hours
    from {{ ref('stg_deel_public__profile_events') }}
    where
        type in (
            'invoices.payment_approved',
            'invoices.processed',
            'invoices.refunded',
            'withdrawal_notification.updated',
            'withdrawals.cancelled',
            'withdrawals.paid',
            'payments.transaction.review_status_changed'
        )
        and actor_type = 'AdminAgent'
        and coalesce(actor_id, '-100') not in ('-100', '430') -- exclude system and alex@deel.com
),

unioned_tasks as (
    select *
    from mobility_tasks

    union all

    select *
    from hrx_onboarding_tasks

    union all

    select *
    from hrx_offboarding_tasks

    union all

    select *
    from hrx_amendment_tasks

    union all

    select *
    from payment_ops_events
),

final as (
    select
        -- IDs
        task_id,

        -- Strings
        'admin' as tool,
        task_id_type,
        team,
        operational_unit,
        task_type,
        task_subtype,

        -- Numerics
        duration_hours,

        -- Timestamps
        started_at,
        completed_at,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['task_id', 'task_id_type', 'task_type']) }} as unique_key

    from unioned_tasks
)

select *
from final
