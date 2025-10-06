--int_adjustments.sql

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}


with adjustments as (
    select * from {{ ref('stg_deel_adjustments__adjustments') }}
),

test_profiles as (
    select distinct test_profile_id
    from {{ ref('stg_test_profiles') }}
),

adjustment_categories as (
    select * from {{ ref('stg_deel_adjustments__categories') }}
),

category_groups as (
    select * from {{ ref('stg_deel_adjustments__category_groups') }}
),

payroll_event_adjustments as (
    select * from {{ ref('stg_deel_adjustments__payroll_event_adjustments') }}
    qualify row_number() over (partition by adjustment_id order by created_at desc) = 1
),

organizations as (
    select * from {{ ref('int_contracts') }}
),

reviews as (
    select * from {{ ref('stg_deel_adjustments__reviews') }}
),

ai_verify_adjustment_histories as (
    select * from {{ ref('stg_deel_adjustments__ai_verify_adjustment_histories') }}
),

adjustment_groups as (
    select * from {{ ref('stg_deel_adjustments__adjustment_groups') }}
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

adjustment_attachments as (
    select
        adjustment_id,
        count(distinct attachment_id) as count_adjustment_attachments
    from {{ ref('stg_deel_adjustments__adjustment_attachments') }}
    group by all
),

adjustment_compliance_issues as (
    select
        adjustment_id,
        listagg(distinct issue, ', ') as adjustments_compliance_issues
    from {{ ref('stg_deel_adjustments__adjustment_compliance_issues') }}
    group by 1
),

adjustment_ocr_issues as (
    select
        adjustment_id,
        listagg(distinct issue, ', ') as adjustments_ocr_issues
    from {{ ref('stg_deel_adjustments__adjustment_ocr_issues') }}
    group by 1
),

last_verification as (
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
    -- taking last reviewed
    qualify row_number() over (partition by b.adjustment_id order by b.reviewed_at desc) = 1
),

last_awaiting_review as (
    select
        b.adjustment_id,
        b.reviewed_at as last_awaiting_review_verified_at
    from {{ ref('stg_deel_adjustments__payroll_verification_details') }} as b
    where b.status in ('AWAITING_REVIEW')
    -- taking last reviewed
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

forex as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

-- Joining adjustment components together
final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['a.adjustments_id', 'a.original_currency_amount', 'a.adjustment_at']) }} as unique_key,
        a.adjustments_id,
        a.contract_oid,
        a.adjuster_profile_id,
        a.adjustment_category_id,
        ac.adjustment_category_group_id,
        ac.deel_adjustment_category_id,
        o.organization_id,
        pe.payroll_event_adjustment_id,
        a.integration_id,
        reviews.reviewer_profile_id,
        a.on_demand_payroll_id,
        lv.last_verified_by_user_id,
        reviews.review_id,
        a.adjustment_group_id,
        a.adjustment_request_oid,
        -- Strings
        a.integration_name,
        a.contract_type,
        a.adjustment_status,
        a.adjustment_title,
        a.adjuster_type,
        a.original_currency,
        ac.adjustment_category_label,
        cg.category_group_label,
        a.adjustment_type,
        a.country,
        a.payroll_verification_status,
        lv.last_verification_reason,
        lv.last_verification_description,
        lv.last_verification_escalation_reason,
        lv.last_verification_escalation_description,
        lv.last_verifier_email,
        lv.last_verification_status,
        case when a.adjustment_status = 'DENIED' then reviews.reason end as decline_reason,
        reviews.status as review_status,
        reviews.reason as review_reason,
        ai.result as ai_review_result,
        ai.category_regulation['boptAction']::text as ai_category_regulation_bopt_action,
        ag.adjustment_group_name,
        ag.adjustment_group_reason,
        ag.adjustment_group_type,
        -- Numerics
        a.original_currency_amount,
        a.contract_currency_amount,
        a.original_currency_amount / forex.fx_rate as adjustment_amount_usd,
        attachments.count_adjustment_attachments,
        case
            -- when first BOP verification happened
            when
                reviews.status = 'APPROVED'
                and reviews.created_at is not null
                and fba.bop_first_verified_at is not null
                then datediff(minute, reviews.created_at, fba.bop_first_verified_at) / 60
            -- when first BOP verification hasn't happened yet but adjustment is in progress
            when
                a.adjustment_status in ('APPROVED', 'PENDING_DEEL_REVIEW')
                and reviews.created_at is not null
                and fba.bop_first_verified_at is null
                and a.payroll_verification_status in ('AWAITING_REVIEW', 'ESCALATED', 'RECLASSIFIED_AS_ALLOWANCE', 'REQUIRES_CLARIFICATION')
                then datediff(minute, reviews.created_at, current_timestamp()) / 60
        end as hours_from_client_review_to_bop_verification_or_now,

        case
            when
                reviews.created_at is not null
                and fba.bop_first_verified_at is not null
                then datediff(minute, reviews.created_at, fba.bop_first_verified_at) / 60
        end as hours_from_client_review_to_first_bop_verification,

        case
            when
                reviews.created_at is not null
                and lv.last_verified_at is not null
                then datediff(minute, reviews.created_at, lv.last_verified_at) / 60
        end as hours_from_client_review_to_last_bop_verification,
        case
            when
                reviews.created_at is not null
                and lv.last_verified_at is not null
                then {{ datediff_seconds_excluding_weekends('reviews.created_at', 'lv.last_verified_at') }} / 3600
        end as business_hours_from_client_review_to_first_bop_verification,

        case
            -- when verification happened
            when
                reviews.status = 'APPROVED'
                and reviews.created_at is not null
                and a.payroll_verification_status in ('APPROVED', 'PROCESSED_WITHOUT_REVIEW')
                and lv.last_verified_at is not null
                then datediff(minute, reviews.created_at, lv.last_verified_at) / 60
            -- when verification hasn't happened yet but adjustment is in progress
            when
                reviews.status = 'APPROVED'
                and reviews.created_at is not null
                and a.payroll_verification_status in ('AWAITING_REVIEW', 'ESCALATED', 'RECLASSIFIED_AS_ALLOWANCE', 'REQUIRES_CLARIFICATION')
                then datediff(minute, reviews.created_at, current_timestamp()) / 60
        end as hours_from_client_review_to_approval_or_now,
        case
            -- when followup review happened
            when
                reviews.status = 'APPROVED' -- approved by client
                and a.payroll_verification_status = 'APPROVED' --approved by BOP
                and a.on_demand_payroll_id is null -- is not ODP
                and reviews.created_at is not null
                and coalesce(hv.count_requires_clarification, 0) > 0
                then datediff(minute, lar.last_awaiting_review_verified_at, lv.last_verified_at) / 60
            -- when followup review hasn't happened yet but adjustment is in progress
            when
                reviews.status = 'APPROVED' -- approved by client
                and a.payroll_verification_status = 'AWAITING_REVIEW' --awaiting review by BOP
                and a.on_demand_payroll_id is null -- is not ODP
                and reviews.created_at is not null
                and coalesce(hv.count_requires_clarification, 0) > 0
                then datediff(minute, lar.last_awaiting_review_verified_at, current_timestamp()) / 60
        end as hours_from_ready_to_followup_review_to_approval_or_now,

        case
            -- when followup review happened
            when
                reviews.status = 'APPROVED' -- approved by client
                and a.payroll_verification_status = 'APPROVED' --approved by BOP
                and a.on_demand_payroll_id is null -- is not ODP
                and reviews.created_at is not null
                and coalesce(hv.count_requires_clarification, 0) > 0
                then {{ datediff_seconds_excluding_weekends('lar.last_awaiting_review_verified_at', 'lv.last_verified_at') }} / 3600
            -- when followup review hasn't happened yet but adjustment is in progress
            when
                reviews.status = 'APPROVED' -- approved by client
                and a.payroll_verification_status = 'AWAITING_REVIEW' --awaiting review by BOP
                and a.on_demand_payroll_id is null -- is not ODP
                and reviews.created_at is not null
                and coalesce(hv.count_requires_clarification, 0) > 0
                then {{ datediff_seconds_excluding_weekends('lar.last_awaiting_review_verified_at', 'current_timestamp()') }} / 3600
        end as business_hours_from_ready_to_followup_review_to_approval_or_now,
        -- Booleans
        lv.is_last_verification_done_by_ai,
        ai.ai_server_response['document_validation']['is_validated']::boolean as is_document_validated_by_ai,
        a.is_compliance_check_executed,
        iff(
            a.payroll_verification_status = 'AWAITING_REVIEW'
            and a.adjustment_status in ('APPROVED', 'PENDING_DEEL_REVIEW') -- approved by client
            and a.on_demand_payroll_id is null -- is not ODP
            and reviews.created_at is not null
            and coalesce(hv.count_requires_clarification, 0) = 0, true, false
        ) as is_awaiting_1st_review,
        iff(
            a.payroll_verification_status = 'AWAITING_REVIEW'
            and a.adjustment_status in ('APPROVED', 'PENDING_DEEL_REVIEW')  -- approved by client
            and a.on_demand_payroll_id is null -- is not ODP
            and reviews.created_at is not null
            and coalesce(hv.count_requires_clarification, 0) > 0, true, false
        ) as is_awaiting_2nd_review,
        hours_from_client_review_to_bop_verification_or_now > 72 as is_bop_sla_breached,
        hours_from_ready_to_followup_review_to_approval_or_now > 24 as is_followup_review_sla_breached,
        -- Dates

        -- Timestamps
        a.created_at,
        a.updated_at,
        a.adjustment_at,
        lv.last_verified_at,
        fba.bop_first_verified_at,
        reviews.created_at as reviewed_at,
        ai.reviewed_at as ai_reviewed_at,

        -- Semi structured data
        ci.adjustments_compliance_issues,
        ocr.adjustments_ocr_issues

    from adjustments as a
        left join adjustment_categories as ac
            on a.adjustment_category_id = ac.category_id
        left join category_groups as cg
            on ac.adjustment_category_group_id = cg.category_group_id
        left join payroll_event_adjustments as pe
            on a.adjustments_id = pe.adjustment_id
        inner join organizations as o
            on a.contract_oid = o.contract_oid
        left join test_profiles as t
            on a.adjuster_profile_id = t.test_profile_id
        left join reviews as reviews
            on a.adjustments_id = reviews.adjustment_id
        left join last_verification as lv
            on a.adjustments_id = lv.adjustment_id
        left join fist_bop_action as fba
            on a.adjustments_id = fba.adjustment_id
        left join forex
            on
                a.original_currency = forex.to_currency
                and forex.conversion_date = a.created_at::date
        left join ai_verify_adjustment_histories as ai
            on a.adjustments_id = ai.adjustment_id
        left join adjustment_groups as ag
            on a.adjustment_group_id = ag.adjustment_group_id
        left join adjustment_attachments as attachments
            on a.adjustments_id = attachments.adjustment_id
        left join adjustment_compliance_issues as ci
            on a.adjustments_id = ci.adjustment_id
        left join adjustment_ocr_issues as ocr
            on a.adjustments_id = ocr.adjustment_id
        left join historical_verifications as hv
            on a.adjustments_id = hv.adjustment_id
        left join last_awaiting_review as lar
            on a.adjustments_id = lar.adjustment_id
    -- filter out test profiles
    where t.test_profile_id is null
    qualify row_number() over (partition by a.adjustments_id order by reviews.created_at desc) = 1 -- choose latest reviewer when more than 1

)

select * from final
