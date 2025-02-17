-- int_salesforce_legalpad_cases.sql

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'sf_case_id',
    tags = ['legalpad']
  )
}}

{% set fast_track_types = ['O-1A', 'EB-1A', 'EB-2 NIW', 'L-1A'] %}
{% set standard_processing_types = ['H-1B', 'H-1B1', 'E-3', 'TN-USCIS', 'TN - Border'] %}
{% set other_case_types = ['EAD/AP Renewal', 'B-1', 'I-539', 'I-485', 'I-485 (Principle)', 'I-485 (Dependent)', 'I-130'] %}
{% set all_case_types = fast_track_types + standard_processing_types + other_case_types %}

with
stg_salesforce_case as (
    select *
    from {{ ref('stg_salesforce_legalpad__case') }}
),

sf_stage_order as (
    select *
    from {{ ref('legalpad_sf_stage_order') }}
),

stg_salesforce_user_owner as (
    select
        stg_salesforce_legalpad__user.user_id as u_id,
        stg_salesforce_legalpad__user.name as case_owner,
        stg_salesforce_legalpad__user.is_imm_spec,
        stg_salesforce_legalpad__user.title as job_title
    from {{ ref('stg_salesforce_legalpad__user') }}
),

stg_salesforce_user_ea as (
    select
        stg_salesforce_legalpad__user.user_id as u_ea_id,
        stg_salesforce_legalpad__user.name as engaged_attorney_name
    from {{ ref('stg_salesforce_legalpad__user') }}
),

stg_salesforce_user_ism as (
    select
        stg_salesforce_legalpad__user.user_id as u_ism_id,
        stg_salesforce_legalpad__user.name as ism_name
    from {{ ref('stg_salesforce_legalpad__user') }}
),

stg_salesforce_recordtype as (
    select
        stg_salesforce_legalpad__recordtype.record_type_id as rt_id,
        stg_salesforce_legalpad__recordtype.name as record_type
    from {{ ref('stg_salesforce_legalpad__recordtype') }}
),

stg_salesforce_contact_ben as (
    select
        stg_salesforce_legalpad__contact.contact_id as c_id,
        stg_salesforce_legalpad__contact.name as beneficiary_name,
        stg_salesforce_legalpad__contact.first_name,
        stg_salesforce_legalpad__contact.last_name,
        stg_salesforce_legalpad__contact.email as beneficiary_email,
        stg_salesforce_legalpad__contact.phone
    from {{ ref('stg_salesforce_legalpad__contact') }}
),

stg_salesforce_contact_company_contact as (
    select
        stg_salesforce_legalpad__contact.contact_id as cc_id,
        stg_salesforce_legalpad__contact.name as company_contact_name,
        stg_salesforce_legalpad__contact.first_name as company_contact_first_name,
        stg_salesforce_legalpad__contact.last_name as company_contact_last_name
    from {{ ref('stg_salesforce_legalpad__contact') }}
),

stg_salesforce_contact_els as (
    select
        stg_salesforce_legalpad__contact.contact_id as c_els_id,
        stg_salesforce_legalpad__contact.name as els_name,
        stg_salesforce_legalpad__contact.first_name as els_firstname,
        stg_salesforce_legalpad__contact.last_name as els_lastname,
        stg_salesforce_legalpad__contact.email as els_email
    from {{ ref('stg_salesforce_legalpad__contact') }}
),

stg_salesforce_account as (
    select
        stg_salesforce_legalpad__account.account_id,
        stg_salesforce_legalpad__account.account_name
    from {{ ref('stg_salesforce_legalpad__account') }}
),

join_all_objects as (
    select
        stg_salesforce_case.sf_case_id,
        stg_salesforce_case.case_number,
        stg_salesforce_case.case_record_subtype_c as case_type,
        stg_salesforce_case.product_to_case_relationship_c as primary_product_type,
        stg_salesforce_case.status as case_status,
        stg_salesforce_case.entered_date_assigned_c as entered_assigned_date,
        stg_salesforce_case.entered_date_case_strategy_c as entered_case_strategy_date,
        stg_salesforce_case.entered_date_draft_client_review_c as entered_draft_client_review_date,
        stg_salesforce_case.entered_date_ready_for_assignment_c as entered_ready_for_assignment_date,
        stg_salesforce_case.entered_stage_date_intakes_c as entered_intakes_date,
        stg_salesforce_case.entered_date_forms_sent_c as entered_forms_sent_date,
        stg_salesforce_case.entered_date_in_progress_drafting_c as entered_in_progress_drafting_date,
        stg_salesforce_case.stage_c as case_stage,
        stg_salesforce_case.substage_c as case_substage,
        stg_salesforce_case.substage_onboarding_c as case_onboarding_substage,
        coalesce(case_substage, case_onboarding_substage) as case_display_substage,
        stg_salesforce_case.subject as case_subject,
        stg_salesforce_user_owner.u_id as case_owner_id,
        stg_salesforce_user_owner.case_owner,
        stg_salesforce_user_owner.job_title,
        stg_salesforce_user_owner.is_imm_spec as is_owned_by_immigration_specialist,
        stg_salesforce_case.ism_c as ism_id,
        stg_salesforce_user_ism.ism_name,
        stg_salesforce_case.engaged_attorney_c as engaged_attorney_id,
        stg_salesforce_user_ea.engaged_attorney_name,
        stg_salesforce_contact_ben.c_id as beneficiary_id,
        stg_salesforce_contact_ben.beneficiary_name,
        stg_salesforce_contact_ben.first_name as beneficiary_first_name,
        stg_salesforce_contact_ben.last_name as beneficiary_last_name,
        stg_salesforce_contact_ben.beneficiary_email,
        stg_salesforce_case.beneficiary_profile_c as beneficiary_type,
        stg_salesforce_account.account_name as company_name,
        stg_salesforce_case.contact_id as company_contact_id,
        stg_salesforce_contact_company_contact.company_contact_name,
        stg_salesforce_contact_company_contact.company_contact_first_name,
        stg_salesforce_contact_company_contact.company_contact_last_name,
        stg_salesforce_case.contact_email as company_contact_email,
        stg_salesforce_case.contact_phone as company_contact_phone,
        stg_salesforce_case.engagement_letter_signatory_case_c as case_els_id,
        stg_salesforce_contact_els.els_name,
        stg_salesforce_contact_els.els_firstname,
        stg_salesforce_contact_els.els_lastname,
        stg_salesforce_contact_els.els_email,
        stg_salesforce_case.created_date as case_create_date,
        stg_salesforce_case.finance_handoff_date_c as case_handoff_to_finance_date,
        stg_salesforce_case.production_start_date_c as case_production_start_date,
        stg_salesforce_case.production_end_date_c as case_production_end_date,
        stg_salesforce_case.approval_date_c as case_approval_date,
        stg_salesforce_case.closed_date as case_closed_date,
        stg_salesforce_case.last_action_c as case_last_action,
        stg_salesforce_case.last_action_date_c as case_last_action_date,
        stg_salesforce_case.points_earned_c as case_incentive_points_earned,
        stg_salesforce_case.petition_token_c as app1_id,
        stg_salesforce_case.app_2_id_c as app2_id,
        stg_salesforce_case.app_2_case_status_c as app2_case_status,
        stg_salesforce_case.app_2_case_page_url_c as app2_case_page_url,
        stg_salesforce_case.app_2_case_gdrive_url_c as app2_case_gdrive_url,
        stg_salesforce_case.app_2_account_gdrive_url_c as app2_account_gdrive_url,
        stg_salesforce_case.app_2_contact_gdrive_url_c as app2_contact_gdrive_url,
        stg_salesforce_case.no_prem_c as case_is_not_prem,
        stg_salesforce_case.cos_or_consular_c as case_processing_type,
        stg_salesforce_case.priority as case_priority,
        stg_salesforce_case.opportunity_c as opportunity_id,
        stg_salesforce_case.account_executive_c as account_executive_id,
        stg_salesforce_case.hold_marker_c as is_on_hold,
        coalesce(
            lower(stg_salesforce_case.subject) like ('%fast%track%') or lower(stg_salesforce_case.subject) like ('%ft%'), false
        ) as is_fast_track,
        coalesce(
            stg_salesforce_case.petition_token_c, stg_salesforce_case.app_2_id_c
        ) as case_product_id,

        -- strings
        coalesce(stg_salesforce_case.stage_c in (
            'Awaiting Assignment',
            'Intakes',
            'Intakes Sent',
            'Intakes Received',
            'Intakes Review',
            'Case Strategy',
            'Drafting + Client Review',
            'RFE Received + Scheduling Call',
            'RFE Strategy',
            'Awaiting RFE Docs/Info',
            'RFE Response Prep',
            'RFE Response Shipping',
            'Denial Received',
            'Shipping'
        )
        and stg_salesforce_case.status in ('Open', 'Pending Assignment'),
        false) as active_case,

        coalesce(stg_salesforce_case.stage_c in (
            'Awaiting Assignment', 'Intakes'
        )
        and stg_salesforce_case.status in ('Open', 'Pending Assignment'),
        false) as intakes_case,

        coalesce(stg_salesforce_case.stage_c in (
            'Case Strategy', 'Drafting + Client Review', 'LCA'
        )
        and stg_salesforce_case.status in ('Open'),
        false) as production_case,

        coalesce(stg_salesforce_case.stage_c in (
            'RFE Response Prep', 'RFE Received + Scheduling Call', 'Awaiting RFE Docs/Info'
        )
        and stg_salesforce_case.status in ('Open'),
        false) as rfe_case,

        coalesce(stg_salesforce_case.stage_c in (
            'Denial Received',
            'Approval Received',
            'Approval Hardcopy Shipping + Case Closed'
        ),
        false) as has_final_decision,

        date(stg_salesforce_case.closed_date)
        - date(stg_salesforce_case.created_date) as case_age_days,

        datediff(day, stg_salesforce_case.production_start_date_c, stg_salesforce_case.production_end_date_c
        ) as case_production_time,
        -- disabling linter for this block because it formats it in a way that is hard to read
        coalesce( --noqa: disable=LT05
            case
                when case_type in ('{{ fast_track_types | join("','") }}') and is_fast_track = false and case_production_time <= '56' then true
                when case_type in ('{{ fast_track_types | join("','") }}') and is_fast_track = true and case_production_time <= '28' then true
            end,
            case
                when case_type in ('{{ standard_processing_types | join("','") }}') and is_fast_track = false and case_production_time <= '42' then true
                when case_type in ('{{ standard_processing_types | join("','") }}') and is_fast_track = true and case_production_time <= '21' then true
            end,
            case
                when case_type in ('{{ other_case_types | join("','") }}') and is_fast_track = false and case_production_time <= '42' then true
                when case_type in ('{{ other_case_types | join("','") }}') and is_fast_track = true and case_production_time <= '21' then true
            end,
            case
                when case_type not in ('{{ all_case_types | join("','") }}') and case_production_time <= '56' then true
            end,
            false
        ) as is_within_production_sla, --noqa: enable=LT05
        sf_stage_order.stage_order,

        -- new field additions
        stg_salesforce_case.priority_date_c as priority_date,
        stg_salesforce_case.an_validity_start_date_c as an_validity_start_date,
        stg_salesforce_case.outgoing_visa_expiry_date_c as outgoing_visa_expiry_date,
        stg_salesforce_case.outgoing_uscis_receipt_number_c as outgoing_uscis_receipt_number,
        stg_salesforce_case.immigration_documents_url_c as immigration_documents_url,
        stg_salesforce_case.beneficiary_birth_country_c as beneficiary_birth_country,
        stg_salesforce_case.spouse_birth_country_c as spouse_birth_country
    from
        stg_salesforce_case
        left join stg_salesforce_recordtype
            on stg_salesforce_case.record_type_id = stg_salesforce_recordtype.rt_id
        left join stg_salesforce_user_owner
            on stg_salesforce_case.owner_id = stg_salesforce_user_owner.u_id
        left join stg_salesforce_user_ea
            on stg_salesforce_case.engaged_attorney_c = stg_salesforce_user_ea.u_ea_id
        left join stg_salesforce_user_ism
            on stg_salesforce_case.ism_c = stg_salesforce_user_ism.u_ism_id
        left join stg_salesforce_contact_ben
            on stg_salesforce_case.beneficiary_applicant_c = stg_salesforce_contact_ben.c_id
        left join stg_salesforce_contact_company_contact
            on stg_salesforce_case.contact_id = stg_salesforce_contact_company_contact.cc_id
        left join stg_salesforce_contact_els
            on stg_salesforce_case.engagement_letter_signatory_case_c = stg_salesforce_contact_els.c_els_id
        left join stg_salesforce_account
            on stg_salesforce_case.account_id = stg_salesforce_account.account_id
        left join sf_stage_order
            on stg_salesforce_case.stage_c = sf_stage_order.stage
)

select distinct *
from join_all_objects
