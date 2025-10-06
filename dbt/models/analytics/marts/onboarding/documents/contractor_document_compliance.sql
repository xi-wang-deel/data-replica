-- contractor_document_compliance.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'onboarding',
        tags = ['hourly', 'product']
    )
}}

with requirement_spine as (
    select *
    from {{ ref('int_contractor_document_requirement_spine') }}
    where
        required_type in ('REQUIRED_NOW', 'REQUIRED_CAN_SUBMIT_LATER')
        and is_active_now = true
    qualify row_number() over (partition by contract_requirement_id, profile_id order by contract_created_at desc) = 1
),

signup_and_onboarding_profiles as (
    select
        profile_id,
        onboarding_completed
    from {{ ref('int_signup_and_onboarding_pivoted') }}
),

profiles as (
    select
        d.profile_id,
        d.created_at
    from
        {{ ref('dim_profile') }} as d
    where d.profile_type = 'contractor'
),

withdrawal_first_paid_at as (
    select
        dp.profile_id as contractor_profile_id,
        min(w.paid_at)::timestamp_ntz as first_withdrawal_paid_at,
        max(dp.created_at) as created_at
    from
        profiles as dp
        inner join {{ ref('withdrawals') }} as w
            on dp.profile_id = w.withdrawer_profile_id
    where w.status = 'paid'
    group by 1
),

int_contractor_document_requirement_spine as (
    select
        rs.profile_id,
        rs.country,
        rs.has_required_docs,
        count(rs.contract_requirement_id) as count_requirements,
        sum(iff(rs.has_file_upload = true, 1, 0)) as count_documents_uploaded,
        max(rs.created_at) as last_file_uploaded_at,
        max(rs.approved_at) as last_file_approved_at,
        max(sop.onboarding_completed) as onboarding_completed_datetime,
        max(w.first_withdrawal_paid_at) as first_withdrawal_paid_at,
        max(w.created_at) as contractor_created_at
    from
        requirement_spine as rs
        left join signup_and_onboarding_profiles as sop
            on rs.profile_id = sop.profile_id
        left join withdrawal_first_paid_at as w
            on rs.profile_id = w.contractor_profile_id
    group by 1, 2, 3
),

final as (
    select
        rs.profile_id as contractor_profile_id,
        rs.country,
        rs.has_required_docs,
        rs.count_requirements,
        rs.count_documents_uploaded,
        rs.count_requirements = rs.count_documents_uploaded as has_met_requirements,
        coalesce(has_met_requirements = true and rs.onboarding_completed_datetime > last_file_uploaded_at, false)
            as has_met_requirements_before_onboarding_completed,
        coalesce(has_met_requirements = true and rs.first_withdrawal_paid_at > last_file_uploaded_at, false)
            as has_met_requirements_before_first_withdrawal,
        rs.last_file_uploaded_at,
        rs.last_file_approved_at,
        rs.onboarding_completed_datetime,
        rs.first_withdrawal_paid_at,
        rs.contractor_created_at
    from
        int_contractor_document_requirement_spine as rs
)

select *
from final
