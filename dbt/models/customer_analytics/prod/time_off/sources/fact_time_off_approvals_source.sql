-- fact_time_off_approvals_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_time_off',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with time_off_approvals as (
    select
        time_off_approval_id,
        time_off_id,
        reviewer_profile_id,
        approval_status,
        comment as approval_comment,
        iff(approval_status = 'APPROVED', updated_at, null) as approved_at,
        updated_at,
        created_at
    from {{ ref('stg_deel_time_off_stream__time_off_approvals') }}
),

time_off_profiles as (
    select
        time_off_profile_id,
        hris_profile_id
    from {{ ref('stg_deel_time_off_stream__profiles') }}
),

hris_profiles as (
    select
        hris_profile_id,
        hris_profile_oid,
        organization_id
    from {{ ref('stg_deel_public_stream__hris_profiles') }}
),

organizations as (
    select
        organization_id,
        organization_uuid
    from {{ ref('stg_deel_public_stream__organizations') }}
),

eor_contracts as ( -- Used to filter out EOR approvals
    select distinct deel_people_id
    from {{ ref('ddd_int_worker_contracts') }}
    where contract_category = 'eor'
),

final as ( -- TODO - filter out approvals for EOR requestors. Not sure how to do this
    select
        approvals.time_off_approval_id,
        approvals.time_off_id,
        reviewer_hris.hris_profile_oid as reviewer_deel_people_id,
        orgs.organization_uuid as organization_id,
        approvals.approval_status,
        approvals.approval_comment,
        approvals.approved_at,
        approvals.updated_at,
        approvals.created_at
    from time_off_approvals as approvals
        left join time_off_profiles as reviewer
            on approvals.reviewer_profile_id = reviewer.time_off_profile_id
        left join hris_profiles as reviewer_hris
            on reviewer.hris_profile_id = reviewer_hris.hris_profile_oid
        left join organizations as orgs
            on reviewer_hris.organization_id = orgs.organization_id
)

select *
from final
