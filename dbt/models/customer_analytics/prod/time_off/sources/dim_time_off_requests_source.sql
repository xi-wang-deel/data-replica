-- dim_time_off_requests_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_time_off',
    tags = ['ddd', 'ddd_source'],
    )
}}

with timeoffs as (
    select *
    from {{ ref('stg_deel_time_off__time_offs') }}
),

timeoff_policies as (
    select *
    from {{ ref('stg_deel_time_off__policies') }}
),

timeoff_employments as (
    select
        time_off_employment_id,
        contract_id,
        accrual_start_date,
    from {{ ref('stg_deel_time_off__employments') }}
),

time_off_profiles as (
    select
        time_off_profile_id,
        hris_profile_id
    from {{ ref('stg_deel_time_off__profiles') }}
),

time_off_types as (
    select
        id,
        time_off_type,
        policy_id
    from {{ ref('stg_deel_time_off__time_off_types') }}
),

time_off_approval_base as (
    select
        time_off_id,
        time_off_approval_id,
        reviewer_deel_people_id,
        approval_status,
        approved_at
    from {{ ref('fact_time_off_approvals_source') }}
),

time_off_approval_object as (
    select
        time_off_id,
        array_agg(
            object_construct(
                'time_off_approval_id', time_off_approval_id,
                'reviewer_deel_people_id', reviewer_deel_people_id,
                'approval_status', approval_status,
                'approved_at', approved_at
            )
        ) as approval_details
    from time_off_approval_base
    group by all
),

timeoff_last_approved_at as (
    select
        time_off_id,
        max(approved_at) as last_approved_at
    from time_off_approval_base
    where approval_status = 'APPROVED'
    group by 1
),

hris_profiles as (
    select
        hris_profile_id,
        hris_profile_oid,
        organization_id
    from {{ ref('stg_deel_public__hris_profiles') }}
),

organizations as (
    select
        organization_id,
        organization_uuid
    from {{ ref('stg_deel_public__organizations') }}
),

final as (
    select
        timeoffs.time_off_id,
        types.policy_id,
        orgs.organization_uuid as organization_id,
        requestor_hris.hris_profile_oid as requestor_deel_people_id,
        recipient_hris.hris_profile_oid as recipient_deel_people_id,
        c.contract_type,
        types.time_off_type,
        timeoffs.start_date,
        timeoffs.end_date,
        tp.name as policy_name,
        tp.accrual_type,
        toe.accrual_start_date,
        tp.entitlement_unit,
        tp.balance_tracking_type,
        tp.tracking_cadence,
        tp.tracking_unit,
        tp.tracking_unit_amount,
        timeoffs.is_paid,
        tp.tracking_start_date,
        timeoffs.half_start_date,
        timeoffs.half_end_date,
        timeoffs.time_off_percentage,
        timeoffs.is_end_date_estimated,
        timeoffs.status,
        timeoffs.reason,
        timeoffs.amount,
        timeoffs.requested_at,
        iff(timeoffs.status in ('APPROVED', 'USED'), approved_at.last_approved_at, null) as last_approved_at,
        approvals.approval_details
    from timeoffs
        left join time_off_profiles as requestor
            on timeoffs.requester_profile_id = requestor.time_off_profile_id
        left join time_off_profiles as recipient
            on timeoffs.recipient_profile_id = recipient.time_off_profile_id
        left join time_off_types as types
            on timeoffs.time_off_type_id = types.id
        left join timeoff_policies as tp
            on types.policy_id = tp.policy_id
        left join timeoff_last_approved_at as approved_at
            on timeoffs.time_off_id = approved_at.time_off_id
        left join time_off_approval_object as approvals
            on timeoffs.time_off_id = approvals.time_off_id
        left join hris_profiles as requestor_hris
            on requestor.hris_profile_id = requestor_hris.hris_profile_oid
        left join hris_profiles as recipient_hris
            on recipient.hris_profile_id = recipient_hris.hris_profile_oid
        left join organizations as orgs
            on coalesce(requestor_hris.organization_id, recipient_hris.organization_id) = orgs.organization_id
        left join timeoff_employments as toe
            on timeoffs.original_employment_id = toe.time_off_employment_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on timeoffs.contract_oid = c.contract_oid
)

select *
from final
where organization_id is not null
