-- onboarding_kyc_status

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "onboarding",
    tags = ["hourly", "product"]
) }}

with contractors_signup_completed as (
    select
        profile_id,
        profile_type,
        current_step,
        current_step_completed_at
    from {{ ref('int_signup_and_onboarding_pivoted') }}
    where
        current_step = 'PROFILE_COMPLETED'
        and profile_type = 'contractor'
),

kyc_pivoting as (
    select
        entity_id,
        max(case when type = 'veriff' then status end) as veriff_screening_status,
        max(case when type = 'veriff' then screening_at end) as veriff_screening_screening_at,
        max(case when type = 'customVerification' then status end) as manual_verification_status,
        max(case when type = 'customVerification' then screening_at end) as manual_verification_screening_at
    from {{ ref('fact_screenings') }}
    where entity_type = 'Profile'
    group by 1
),

additions as (
    select
        entity_id,
        veriff_screening_status,
        veriff_screening_screening_at,
        manual_verification_status,
        manual_verification_screening_at,
        case
            when veriff_screening_status = 'failed' or veriff_screening_status = 'suspected' then 'rejected'
            when veriff_screening_status = 'trusted' or veriff_screening_status = 'verified' then 'verified'
        end as final_veriff_status,
        case
            when manual_verification_status = 'failed' then 'rejected'
            when manual_verification_status = 'passed' then 'verified'
            when manual_verification_status = 'pending' then 'pending'
        end as final_manual_verification_status
    from kyc_pivoting
),

final as (
    select
        so.profile_id as signup_profile_id,
        so.profile_type,
        so.current_step_completed_at as signup_completed_timestamp,
        ad.entity_id as verification_profile_id,
        ad.veriff_screening_status,
        ad.veriff_screening_screening_at,
        ad.manual_verification_status,
        ad.manual_verification_screening_at,
        ad.final_veriff_status,
        ad.final_manual_verification_status,
        case
            when ad.final_veriff_status = 'verified' and ad.final_manual_verification_status is null then 'veriff verified'
            when ad.final_veriff_status = 'verified' and ad.final_manual_verification_status = 'verified' then 'veriff verified'
            when ad.final_veriff_status = 'verified' and ad.final_manual_verification_status = 'pending' then 'veriff verified'
            when ad.final_veriff_status = 'rejected' and ad.final_manual_verification_status = 'verified' then 'manual verified'
            when ad.final_veriff_status is null and ad.final_manual_verification_status = 'verified' then 'manual verified'
            when ad.final_veriff_status = 'rejected' and ad.final_manual_verification_status = 'rejected' then 'veriff rejected'
            when ad.final_veriff_status = 'rejected' and ad.final_manual_verification_status is null then 'veriff rejected'
            when ad.final_veriff_status = 'rejected' and ad.final_manual_verification_status = 'pending' then 'veriff rejected'
            when ad.final_veriff_status is null and ad.final_manual_verification_status = 'rejected' then 'manual rejected'
            when ad.final_veriff_status = 'verified' and ad.final_manual_verification_status = 'rejected' then 'manual rejected'
            when ad.final_veriff_status is null and ad.final_manual_verification_status is null then 'pending'
        end as final_kyc_status,
        case
            when datediff(days, so.current_step_completed_at, ad.veriff_screening_screening_at) <= 30 then '<= 30 days'
            when datediff(days, so.current_step_completed_at, ad.veriff_screening_screening_at) > 30 then '> 30 days'
        end as veriff_verification_time_from_signup,
        case
            when datediff(days, so.current_step_completed_at, ad.manual_verification_screening_at) <= 30 then '<= 30 days'
            when datediff(days, so.current_step_completed_at, ad.manual_verification_screening_at) > 30 then '> 30 days'
        end as manual_verification_time_from_signup,
        case
            when final_kyc_status = 'pending' and datediff(days, so.current_step_completed_at, current_date) <= 30 then '<= 30 days'
            when final_kyc_status = 'pending' and datediff(days, so.current_step_completed_at, current_date) > 30 then '> 30 days'
        end as pending_verification_time_from_signup,
        case
            when final_kyc_status like '%veriff%' then veriff_verification_time_from_signup
            when final_kyc_status like '%manual%' then manual_verification_time_from_signup
            when final_kyc_status = 'pending' then pending_verification_time_from_signup
        end as filter_30_days
    from contractors_signup_completed as so
        left join additions as ad
            on so.profile_id = ad.entity_id
)

select * from final
