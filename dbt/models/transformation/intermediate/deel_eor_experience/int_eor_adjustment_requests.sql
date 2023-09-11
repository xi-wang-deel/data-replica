-- int_eor_adjustment_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'adjustment_request_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with employment_payout_packages_count_not_completed as ( -- introduce CTE to group payout packages by payroll event - caused an issue on 9/11/2023
    select
        payroll_event_id,
        count_if(is_completed = false) as count_not_completed
    from {{ ref('stg_deel_employment__payout_packages') }}
    group by 1
),

employment_payout_packages_relabeled as ( -- CTE to label any payroll event with NO incomplete packages as complete. If any are incomplete, label event incomplete.
    select
        payroll_event_id,
        iff(count_not_completed = 0, true, false) as is_completed
    from employment_payout_packages_count_not_completed
),

final as (
    select
        -- IDs
        ar.adjustment_request_id,
        ar.eor_contract_id,
        ar.hourly_report_id,
        ar.adjuster_profile_id,
        ar.reviewer_profile_id,
        ar.payroll_verification_detail_id,
        ar.expensify_id,
        ar.s3_file_id,
        ar.payroll_report_column_id,
        ar.payroll_event_id,
        ar.recurring_adjustment_request_id,
        ar.fixed_adjustment_id,
        fa.fixed_adjustment_id is not null as has_fixed_adjustment_from_quote_flow,
        ar.adjustment_category_id,
        pvd.verified_by_user_id,
        ar.one_off_payment_id,

        -- Strings
        ar.original_currency,
        ar.original_value,
        ar.description,
        ar.adjuster_type,
        ar.status,
        ar.payroll_event_reference,
        ar.title,
        ar.payroll_verification_status,
        ar.decline_reason,
        ac.adjustment_category_name,
        acg.adjustment_category_group_name,
        acg.payroll_report_column_system_name,
        pvd.escalation_reason,
        pvd.escalation_description,
        u.email as verified_by,

        -- Numerics
        ar.amount,

        -- Booleans
        ar.is_recurring,
        pp.is_completed as is_payout_package_completed,

        -- Dates

        -- Timestamps
        ar.reviewed_at,
        ar.created_at,
        ar.updated_at,
        pvd.verified_at

        -- Semi-structured data

    from {{ ref('stg_deel_eor_experience__eor_adjustment_requests') }} ar
    left join {{ ref('stg_deel_eor_experience__fixed_adjustments') }} fa
        on fa.fixed_adjustment_id = ar.fixed_adjustment_id
    left join {{ ref('stg_deel_eor_experience__adjustment_categories') }} ac
        on ac.adjustment_category_id = ar.adjustment_category_id
    left join {{ ref('stg_deel_eor_experience__adjustment_category_groups') }} acg
        on acg.adjustment_category_group_id = ac.adjustment_category_group_id
    left join {{ ref('stg_deel_eor_experience__payroll_verification_details') }} pvd
        on ar.payroll_verification_detail_id = pvd.payroll_verification_detail_id
    left join {{ ref('stg_deel_public__users') }} u
        on pvd.verified_by_user_id = u.user_id
    left join employment_payout_packages_relabeled as pp
        on pp.payroll_event_id = ar.payroll_event_id
)

select *
from final
