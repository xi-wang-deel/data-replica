-- contractor_document_compliance.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'product',
        tags = ['hourly', 'product']
    )
}}

with requirement_spine as (
    select *
    from {{ ref('int_contractor_document_requirement_spine') }} as rs
    where rs.is_optional = false
),

signup_and_onboarding as (
    select *
    from {{ ref('signup_and_onboarding') }}
),

profiles as (
    select
        profile_id,
        created_at
    from {{ ref('dim_profile') }}
    where profile_type = 'contractor'
),

withdrawal_first_paid_at as (
    select
        dp.profile_id as contractor_profile_id,
        min(w.paid_at)::timestamp_ntz as first_withdrawal_paid_at,
        max(dp.created_at) as created_at
    from
        profiles as dp
        inner join {{ ref('withdrawals') }} as w
            on w.withdrawer_profile_id = dp.profile_id
    where w.status = 'paid'
    group by 1
),

int_contractor_document_requirement_spine as (
    select
        rs.profile_id,
        rs.country,
        count(rs.contract_requirement_id) as count_requirements,
        sum(iff(rs.has_file_upload = true, 1, 0)) as count_documents_uploaded,
        max(rs.created_at) as last_file_uploaded_at,
        max(rs.approved_at) as last_file_approved_at,
        max(so.onboarding_completed_datetime) as onboarding_completed_datetime,
        max(w.first_withdrawal_paid_at) as first_withdrawal_paid_at,
        max(w.created_at) as contractor_created_at
    from
        requirement_spine as rs
        left join signup_and_onboarding as so
            on so.profile_id = rs.profile_id
        left join withdrawal_first_paid_at as w
            on w.contractor_profile_id = rs.profile_id
    group by 1, 2
),

final as (
    select
        rs.profile_id as contractor_profile_id,
        rs.country,
        rs.count_requirements,
        rs.count_documents_uploaded,
        rs.count_requirements = rs.count_documents_uploaded as has_met_requirements,
        coalesce(has_met_requirements = true and rs.onboarding_completed_datetime > last_file_uploaded_at, false) as has_met_requirements_before_onboarding_completed,
        coalesce(has_met_requirements = true and rs.first_withdrawal_paid_at > last_file_uploaded_at, false) as has_met_requirements_before_first_payment,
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
