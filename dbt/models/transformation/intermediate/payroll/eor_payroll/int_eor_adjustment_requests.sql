-- int_eor_adjustment_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'adjustment_request_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with last_verification as (
    select
        b.adjustment_request_id,
        b.status as last_verification_status,
        b.verified_at as last_verified_at,
        b.verified_by_user_id as last_verified_by_user_id,
        b.reviewed_by_ai as is_last_verification_done_by_ai,
        b.escalation_reason as last_verification_escalation_reason,
        b.escalation_description as last_verification_escalation_description,
        b.reason as last_verification_reason,
        b.description as last_verification_description,
        u.email as last_verifier_email
    from
        {{ ref('stg_deel_eor_experience__payroll_verification_details') }} as b
        left join {{ ref('stg_deel_public__users') }} as u
            on b.verified_by_user_id = u.user_id
    qualify row_number() over (partition by b.adjustment_request_id order by b.verified_at desc) = 1
),

fist_bop_action as (
    select
        b.adjustment_request_id,
        b.status as first_bop_status,
        b.verified_at as bop_first_verified_at,
        b.verified_by_user_id as bop_first_verified_by_user_id,
        b.reason as bop_first_verification_reason,
        b.description as bop_first_verification_description,
        u.email as bop_first_verifier_email
    from
        {{ ref('stg_deel_eor_experience__payroll_verification_details') }} as b
        left join {{ ref('stg_deel_public__users') }} as u
            on b.verified_by_user_id = u.user_id
    where b.status in ('APPROVED', 'ESCALATED', 'RECLASSIFIED_AS_ALLOWANCE', 'REQUIRES_CLARIFICATION')
    qualify row_number() over (partition by b.adjustment_request_id order by b.verified_at asc) = 1
),

last_awaiting_review as (
    select
        b.adjustment_request_id,
        b.verified_at as last_awaiting_review_verified_at
    from
        {{ ref('stg_deel_eor_experience__payroll_verification_details') }} as b
        left join {{ ref('stg_deel_public__users') }} as u
            on b.verified_by_user_id = u.user_id
    where b.status in ('AWAITING_REVIEW')
    qualify row_number() over (partition by b.adjustment_request_id order by b.verified_at desc) = 1
),

historical_verifications as (
    select
        adjustment_request_id,
        count(case when status = 'AWAITING_REVIEW' then 1 end) as count_awaiting_review,
        count(case when status = 'REQUIRES_CLARIFICATION' then 1 end) as count_requires_clarification,
        count(case when status = 'REQUIRES_CLARIFICATION' and verified_at >= '2023-09-12' then 1 end) as count_requires_clarification_new_supporting_docs -- count cases after 2023-09-12, when new supporting docs flow is live
    from
        {{ ref('stg_deel_eor_experience__payroll_verification_details') }}
    group by 1
),

new_supporting_docs_uploaded as (
    select
        adjustment_request_id,
        count(adjustment_history_id) as count_new_supporting_docs_uploaded
    from
        {{ ref('stg_deel_eor_experience__adjustment_histories') }}
    group by 1
),

forex as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

eor_contract as (
    select
        ec.eor_contract_id,
        c.currency
    from {{ ref('stg_deel_public__eor_contracts') }} as ec
        left join {{ ref('stg_deel_public__contract') }} as c
            on ec.contract_id = c.contract_id
),

payout_packages as (
    select
        payroll_event_id,
        max(is_completed) as is_completed
    from {{ ref('stg_deel_employment__payout_packages') }}
    where
        payout_type not in ('EOR_LIABILITIES', 'GP_LIABILITIES')
    group by 1

),

final as (
    select
        -- IDs
        ar.adjustment_request_id,
        ar.eor_contract_id,
        ar.hourly_report_id,
        ar.adjuster_profile_id,
        ar.reviewer_profile_id,
        ar.expensify_id,
        ar.s3_file_id,
        ar.payroll_report_column_id,
        ar.payroll_event_id,
        ar.recurring_adjustment_request_id,
        ar.fixed_adjustment_id,
        fa.fixed_adjustment_id is not null as has_fixed_adjustment_from_quote_flow,
        ar.adjustment_category_id,
        ar.one_off_payment_id,
        lv.last_verified_by_user_id,
        fba.bop_first_verified_by_user_id,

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
        prc.system_name as payroll_report_column_system_name,
        lv.last_verification_status,
        lv.last_verification_escalation_reason,
        lv.last_verification_escalation_description,
        lv.last_verification_reason,
        lv.last_verification_description,
        lv.last_verifier_email,
        fba.first_bop_status,
        fba.bop_first_verification_reason,
        fba.bop_first_verification_description,
        fba.bop_first_verifier_email,
        eorc.currency as contract_currency,

        -- Numerics
        ar.amount,
        ar.amount / forex.fx_rate as amount_usd,
        hv.count_requires_clarification,
        hv.count_awaiting_review,
        hv.count_requires_clarification_new_supporting_docs,
        nsdu.count_new_supporting_docs_uploaded,
        case
            -- when first BOP verification happened
            when
                ar.status = 'APPROVED'
                and ar.reviewed_at is not null
                and fba.bop_first_verified_at is not null
                then datediff(minute, ar.reviewed_at, fba.bop_first_verified_at) / 60
            -- when first BOP verification hasn't happened yet but adjustment is in progress
            when
                ar.status = 'APPROVED'
                and ar.reviewed_at is not null
                and fba.bop_first_verified_at is null
                and ar.payroll_verification_status in ('AWAITING_REVIEW', 'ESCALATED', 'RECLASSIFIED_AS_ALLOWANCE', 'REQUIRES_CLARIFICATION')
                then datediff(minute, ar.reviewed_at, current_timestamp()) / 60
        end as hours_from_client_review_to_bop_verification_or_now,

        case
            when
                ar.reviewed_at is not null
                and fba.bop_first_verified_at is not null
                then datediff(minute, ar.reviewed_at, fba.bop_first_verified_at) / 60
        end as hours_from_client_review_to_first_bop_verification,

        case
            when
                ar.reviewed_at is not null
                and lv.last_verified_at is not null
                then datediff(minute, ar.reviewed_at, lv.last_verified_at) / 60
        end as hours_from_client_review_to_last_bop_verification,

        case
            -- when verification happened
            when
                ar.status = 'APPROVED'
                and ar.reviewed_at is not null
                and ar.payroll_verification_status in ('APPROVED', 'PROCESSED_WITHOUT_REVIEW')
                and lv.last_verified_at is not null
                then datediff(minute, ar.reviewed_at, lv.last_verified_at) / 60
            -- when verification hasn't happened yet but adjustment is in progress
            when
                ar.status = 'APPROVED'
                and ar.reviewed_at is not null
                and ar.payroll_verification_status in ('AWAITING_REVIEW', 'ESCALATED', 'RECLASSIFIED_AS_ALLOWANCE', 'REQUIRES_CLARIFICATION')
                then datediff(minute, ar.reviewed_at, current_timestamp()) / 60
        end as hours_from_client_review_to_approval_or_now,
        case
            -- when followup review happened
            when
                ar.status = 'APPROVED' -- approved by client
                and ar.payroll_verification_status = 'APPROVED' --approved by BOP
                and ar.one_off_payment_id is null -- is not ODP
                and ar.reviewed_at is not null
                and coalesce(hv.count_requires_clarification, 0) > 0
                then datediff(minute, lar.last_awaiting_review_verified_at, lv.last_verified_at) / 60
            -- when followup review hasn't happened yet but adjustment is in progress
            when
                ar.status = 'APPROVED' -- approved by client
                and ar.payroll_verification_status = 'AWAITING_REVIEW' --awaiting review by BOP
                and ar.one_off_payment_id is null -- is not ODP
                and ar.reviewed_at is not null
                and coalesce(hv.count_requires_clarification, 0) > 0
                then datediff(minute, lar.last_awaiting_review_verified_at, current_timestamp()) / 60
        end as hours_from_ready_to_followup_review_to_approval_or_now,

        -- Booleans
        ar.is_recurring,
        pp.is_completed as is_payout_package_completed,
        lv.is_last_verification_done_by_ai,
        iff(
            ar.payroll_verification_status = 'AWAITING_REVIEW'
            and ar.status = 'APPROVED' -- approved by client
            and ar.one_off_payment_id is null -- is not ODP
            and ar.reviewed_at is not null
            and coalesce(hv.count_requires_clarification, 0) = 0, true, false
        ) as is_awaiting_1st_review,
        iff(
            ar.payroll_verification_status = 'AWAITING_REVIEW'
            and ar.status = 'APPROVED' -- approved by client
            and ar.one_off_payment_id is null -- is not ODP
            and ar.reviewed_at is not null
            and coalesce(hv.count_requires_clarification, 0) > 0, true, false
        ) as is_awaiting_2nd_review,
        iff(
            payroll_report_column_system_name = 'EXPENSE'
            and ar.one_off_payment_id is null, true, false
        ) as is_on_expenses_board,
        hours_from_client_review_to_bop_verification_or_now > 72 as is_bop_sla_breached,
        hours_from_client_review_to_approval_or_now > 72 as is_total_processing_time_sla_breached,
        hours_from_ready_to_followup_review_to_approval_or_now > 24 as is_followup_review_sla_breached,

        -- Dates

        -- Timestamps
        ar.reviewed_at,
        ar.created_at,
        ar.updated_at,
        lv.last_verified_at,
        fba.bop_first_verified_at,
        lar.last_awaiting_review_verified_at

        -- Semi-structured data

    from {{ ref('stg_deel_eor_experience__eor_adjustment_requests') }} as ar
        left join {{ ref('stg_deel_eor_experience__fixed_adjustments') }} as fa
            on ar.fixed_adjustment_id = fa.fixed_adjustment_id
        left join {{ ref('stg_deel_eor_experience__adjustment_categories') }} as ac
            on ar.adjustment_category_id = ac.adjustment_category_id
        left join {{ ref('stg_deel_eor_experience__adjustment_category_groups') }} as acg
            on ac.adjustment_category_group_id = acg.adjustment_category_group_id
        left join payout_packages as pp
            on ar.payroll_event_id = pp.payroll_event_id
        left join {{ ref('stg_deel_employment__payroll_report_columns') }} as prc
            on ar.payroll_report_column_id = prc.payroll_report_column_id
        left join last_verification as lv
            on ar.adjustment_request_id = lv.adjustment_request_id
        left join fist_bop_action as fba
            on ar.adjustment_request_id = fba.adjustment_request_id
        left join historical_verifications as hv
            on ar.adjustment_request_id = hv.adjustment_request_id
        left join last_awaiting_review as lar
            on ar.adjustment_request_id = lar.adjustment_request_id
        left join eor_contract as eorc
            on ar.eor_contract_id = eorc.eor_contract_id
        left join new_supporting_docs_uploaded as nsdu
            on ar.adjustment_request_id = nsdu.adjustment_request_id
        left join forex
            on
                eorc.currency = forex.to_currency
                and forex.conversion_date = date(ar.created_at)
)

select *
from final
