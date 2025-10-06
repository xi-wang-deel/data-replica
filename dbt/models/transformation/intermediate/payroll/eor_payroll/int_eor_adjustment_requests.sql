-- int_eor_adjustment_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'adjustment_request_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with last_verification as (
    select
        b.adjustment_id,
        b.status as last_verification_status,
        b.reviewed_at as last_verified_at,
        b.reviewed_user_id as last_verified_by_user_id,
        b.is_reviewed_by_ai as is_last_verification_done_by_ai,
        b.reason as last_verification_reason,
        b.description as last_verification_description,
        b.reason as last_verification_escalation_reason,
        b.description as last_verification_escalation_description,
        u.email as last_verifier_email
    from
        {{ ref('stg_deel_adjustments__payroll_verification_details') }} as b
        left join {{ ref('stg_deel_public__profile') }} as u
            on b.reviewed_user_id = u.profile_id
    qualify row_number() over (partition by b.adjustment_id order by b.reviewed_at desc) = 1
),

fist_bop_action as (
    select
        b.adjustment_id,
        b.status as first_bop_status,
        b.reviewed_at as bop_first_verified_at,
        b.reviewed_user_id as bop_first_verified_by_user_id,
        b.reason as bop_first_verification_reason,
        b.description as bop_first_verification_description,
        u.email as bop_first_verifier_email
    from
        {{ ref('stg_deel_adjustments__payroll_verification_details') }} as b
        left join {{ ref('stg_deel_public__profile') }} as u
            on b.reviewed_user_id = u.profile_id
    where b.status in ('APPROVED', 'ESCALATED', 'RECLASSIFIED_AS_ALLOWANCE', 'REQUIRES_CLARIFICATION')
    qualify row_number() over (partition by b.adjustment_id order by b.reviewed_at asc) = 1
),

last_awaiting_review as (
    select
        b.adjustment_id,
        b.reviewed_at as last_awaiting_review_verified_at
    from {{ ref('stg_deel_adjustments__payroll_verification_details') }} as b
    where b.status in ('AWAITING_REVIEW')
    qualify row_number() over (partition by b.adjustment_id order by b.reviewed_at desc) = 1
),

historical_verifications as (
    select
        adjustment_id,
        count(case when status = 'AWAITING_REVIEW' then 1 end) as count_awaiting_review,
        count(case when status = 'REQUIRES_CLARIFICATION' then 1 end) as count_requires_clarification,
        count(case when status = 'REQUIRES_CLARIFICATION' and reviewed_at >= '2023-09-12' then 1 end) as count_requires_clarification_new_supporting_docs -- count cases after 2023-09-12, when new supporting docs flow is live
    from
        {{ ref('stg_deel_adjustments__payroll_verification_details') }}
    group by 1
),

new_supporting_docs_uploaded as (
    select
        adjustment_id as adjustment_request_id,
        count(adjustment_history_id) as count_new_supporting_docs_uploaded
    from
        {{ ref('stg_deel_adjustments__histories') }}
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

adjustments as (
    select
        a.*,
        case when a.adjustment_status = 'DENIED' then rv.reason end as decline_reason,
        hr.hourly_report_id,
        prc.payroll_report_column_id,
        att.file_key as s3_file_id,
        pr.payroll_event_adjustment_id,
        pr.adjustment_id,
        pr.payroll_event_id,
        rv.review_id,
        rv.reviewer_profile_id,
        rv.status,
        rv.reason,
        rv.created_at as reviewed_at,
        ce.eor_contract_id
    from {{ ref('stg_deel_adjustments__adjustments') }} as a
        left join {{ ref('stg_deel_public__contract') }} as c
            on a.contract_oid = c.contract_oid
        left join {{ ref('stg_deel_public__eor_contracts') }} as ce
            on c.contract_id = ce.contract_id
        left join {{ ref('stg_deel_adjustments__payroll_event_adjustments') }} as pr
            on a.adjustments_id = pr.adjustment_id
        left join {{ ref('stg_deel_adjustments__reviews') }} as rv
            on a.adjustments_id = rv.adjustment_id
        left join {{ ref('stg_deel_adjustments__adjustment_attachments') }} as aa
            on a.adjustments_id = aa.adjustment_id
        left join {{ ref('stg_deel_adjustments__attachments') }} as att
            on aa.attachment_id = att.attachment_id
        left join {{ ref('stg_deel_public__hourly_report') }} as hr
            on a.adjustments_id = hr.adjustment_service_id
        left join {{ ref('stg_deel_employment__payroll_report_columns') }} as prc
            on a.adjustment_type = prc.system_name
    where a.contract_type = 'eor'
    qualify row_number() over (partition by a.adjustments_id order by rv.created_at desc) = 1 --- more than one review so we take the latest value
),

final as (
    select
        -- IDs
        ar.adjustments_id as adjustment_request_id,
        ar.adjustment_request_oid,
        ar.legacy_eor_adjustment_id,
        ar.eor_contract_id,
        ar.adjuster_profile_id,
        ar.reviewer_profile_id,
        ar.payroll_report_column_id,
        ar.payroll_event_id,
        ar.fixed_adjustment_id,
        fa.fixed_adjustment_id is not null as has_fixed_adjustment_from_quote_flow,
        ar.adjustment_category_id,
        lv.last_verified_by_user_id,
        fba.bop_first_verified_by_user_id,
        ar.payroll_event_adjustment_id,
        ar.on_demand_payroll_id as one_off_payment_id,
        ar.recurring_adjustment_id as recurring_adjustment_request_id,
        case when ar.integration_id in ('expensify', 'expensify2') then ar.integration_id end as expensify_id,
        ar.s3_file_id,
        ar.hourly_report_id,
        -- Strings
        ar.decline_reason,
        ar.description,
        ar.adjuster_type,
        ar.adjustment_status as status,
        ar.payroll_verification_status,
        ar.adjustment_title,
        ar.adjustment_type,
        ac.adjustment_category_label as adjustment_category_name,
        acg.category_group_label as adjustment_category_group_name,
        prc.payroll_report_column_system_name,
        lv.last_verification_status,
        lv.last_verification_reason,
        lv.last_verification_description,
        lv.last_verification_escalation_reason,
        lv.last_verification_escalation_description,
        lv.last_verifier_email,
        fba.first_bop_status,
        fba.bop_first_verification_reason,
        fba.bop_first_verification_description,
        fba.bop_first_verifier_email,
        ar.original_currency,
        eorc.currency as contract_currency,
        ar.payroll_event_reference,

        -- Numerics
        ar.contract_currency_amount,
        ar.original_currency_amount,
        round(ar.original_currency_amount / forex.fx_rate, 2) as amount_usd,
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
                ar.adjustment_status in ('APPROVED', 'PENDING_DEEL_REVIEW')
                and ar.reviewed_at is not null
                and fba.bop_first_verified_at is null
                and ar.payroll_verification_status in ('AWAITING_REVIEW', 'ESCALATED', 'RECLASSIFIED_AS_ALLOWANCE', 'REQUIRES_CLARIFICATION')
                then datediff(minute, ar.reviewed_at, current_timestamp()) / 60
        end as hours_from_client_review_to_bop_verification_or_now,

        case
            when
                ar.reviewed_at is not null
                and fba.bop_first_verified_at is not null
                then datediff(second, ar.reviewed_at, fba.bop_first_verified_at) / 3600
        end as hours_from_client_review_to_first_bop_verification,

        case
            when
                ar.reviewed_at is not null
                and fba.bop_first_verified_at is not null
                then {{ datediff_seconds_excluding_weekends('ar.reviewed_at', 'fba.bop_first_verified_at') }} / 3600
        end as business_hours_from_client_review_to_first_bop_verification,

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
                and one_off_payment_id is null -- is not ODP
                and ar.reviewed_at is not null
                and coalesce(hv.count_requires_clarification, 0) > 0
                then datediff(second, lar.last_awaiting_review_verified_at, lv.last_verified_at) / 3600
            -- when followup review hasn't happened yet but adjustment is in progress
            when
                ar.status = 'APPROVED' -- approved by client
                and ar.payroll_verification_status = 'AWAITING_REVIEW' --awaiting review by BOP
                and one_off_payment_id is null -- is not ODP
                and ar.reviewed_at is not null
                and coalesce(hv.count_requires_clarification, 0) > 0
                then datediff(second, lar.last_awaiting_review_verified_at, current_timestamp()) / 3600
        end as hours_from_ready_to_followup_review_to_approval_or_now,

        case
            -- when followup review happened
            when
                ar.status = 'APPROVED' -- approved by client
                and ar.payroll_verification_status = 'APPROVED' --approved by BOP
                and one_off_payment_id is null -- is not ODP
                and ar.reviewed_at is not null
                and coalesce(hv.count_requires_clarification, 0) > 0
                then {{ datediff_seconds_excluding_weekends('lar.last_awaiting_review_verified_at', 'lv.last_verified_at') }} / 3600
            -- when followup review hasn't happened yet but adjustment is in progress
            when
                ar.status = 'APPROVED' -- approved by client
                and ar.payroll_verification_status = 'AWAITING_REVIEW' --awaiting review by BOP
                and one_off_payment_id is null -- is not ODP
                and ar.reviewed_at is not null
                and coalesce(hv.count_requires_clarification, 0) > 0
                then {{ datediff_seconds_excluding_weekends('lar.last_awaiting_review_verified_at', 'current_timestamp()') }} / 3600
        end as business_hours_from_ready_to_followup_review_to_approval_or_now,


        -- Boolean
        ar.is_recurring,
        pp.is_completed as is_payout_package_completed,
        lv.is_last_verification_done_by_ai,
        hours_from_client_review_to_bop_verification_or_now > 72 as is_bop_sla_breached,
        hours_from_client_review_to_approval_or_now > 72 as is_total_processing_time_sla_breached,
        iff(
            ar.payroll_verification_status = 'AWAITING_REVIEW'
            and ar.adjustment_status in ('APPROVED', 'PENDING_DEEL_REVIEW') -- approved by client
            and ar.on_demand_payroll_id is null -- is not ODP
            and ar.reviewed_at is not null
            and coalesce(hv.count_requires_clarification, 0) = 0, true, false
        ) as is_awaiting_1st_review,
        iff(
            ar.payroll_verification_status = 'AWAITING_REVIEW'
            and ar.adjustment_status in ('APPROVED', 'PENDING_DEEL_REVIEW') -- approved by client
            and ar.on_demand_payroll_id is null -- is not ODP
            and ar.reviewed_at is not null
            and coalesce(hv.count_requires_clarification, 0) > 0, true, false
        ) as is_awaiting_2nd_review,
        iff(
            prc.payroll_report_column_system_name = 'EXPENSE'
            and ar.on_demand_payroll_id is null, true, false
        ) as is_on_expenses_board,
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

    from adjustments as ar
        left join {{ ref('stg_deel_eor_experience__fixed_adjustments') }} as fa
            on ar.fixed_adjustment_id = fa.fixed_adjustment_id
        left join {{ ref('stg_deel_adjustments__categories') }} as ac
            on ar.adjustment_category_id = ac.category_id
        left join {{ ref('stg_deel_adjustments__category_groups') }} as acg
            on ac.category_id = acg.category_group_id
        left join payout_packages as pp
            on ar.payroll_event_id = pp.payroll_event_id
        left join {{ ref('stg_deel_adjustments__country_adjustment_categories') }} as prc
            on ac.category_id = prc.country_adjustment_category_id
        left join last_verification as lv
            on ar.adjustments_id = lv.adjustment_id
        left join fist_bop_action as fba
            on ar.adjustments_id = fba.adjustment_id
        left join historical_verifications as hv
            on ar.adjustments_id = hv.adjustment_id
        left join last_awaiting_review as lar
            on ar.adjustments_id = lar.adjustment_id
        left join eor_contract as eorc
            on ar.eor_contract_id = eorc.eor_contract_id
        left join new_supporting_docs_uploaded as nsdu
            on ar.adjustments_id = nsdu.adjustment_request_id
        left join forex
            on
                ar.original_currency = forex.to_currency
                and forex.conversion_date = date(ar.created_at)
)

select *
from final
