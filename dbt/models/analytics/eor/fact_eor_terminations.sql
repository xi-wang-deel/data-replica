{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

with steps as (
    select
        eor_termination_id,
        max(case when label = 'REQUEST' then confirmed_at end) as step_0_request_confirmed_at,
        max(case when label = 'EX_REVIEW' then confirmed_at end) as step_1_ex_review_confirmed_at,
        max(case when label = 'CSM_REVIEW' then confirmed_at end) as step_2_csm_review_confirmed_at,
        max(case when label = 'LEGAL_REVIEW' then confirmed_at end) as step_3_legal_review_confirmed_at,
        max(case when label = 'RESIGNATION' then confirmed_at end) as step_4_resignation_confirmed_at,
        max(case when label = 'END_DETAILS' then confirmed_at end) as step_5_end_details_confirmed_at,
        max(case when label = 'OFFBOARDING_PAYMENTS' then confirmed_at end) as step_6_offboarding_payments_confirmed_at,
        max(case when label = 'DOCUMENTS' then confirmed_at end) as step_7_documents_confirmed_at,
        max(case when label = 'UNENROLLMENT' then confirmed_at end) as step_8_unenrollment_confirmed_at,
        max(case when label = 'OFFCYCLE_INVOICE' then confirmed_at end) as step_9_offcycle_invoice_confirmed_at,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then confirmed_at end) as step_10_fee_and_adjustments_confirmed_at,
        max(case when label = 'DEPOSIT_REFUND' then confirmed_at end) as step_11_deposit_refund_confirmed_at
    from {{ source('deel_public', 'eor_termination_steps') }}
    group by 1
),

assignee as (
    select
        user_id,
        email
    from {{ ref('dim_user') }}
)

select
    t.termination_id,
    t.end_date,
    t.severance_state,
    t.legal_fee_amount,
    t.termination_type,
    t.pto_state,
    t.tags,
    t.final_invoice_type,
    t.ex_assignee_id,
    t.severance_amount,
    t.client_desired_end_date,
    t.pto_amount,
    t.eor_contract_id,
    t.legal_fee_state,
    t.requester_id,
    t.status,
    t.created_at,
    t.updated_at,
    t.deleted_at,
    a.email as ex_assignee_email,
    s.step_0_request_confirmed_at,
    s.step_1_ex_review_confirmed_at,
    s.step_2_csm_review_confirmed_at,
    s.step_3_legal_review_confirmed_at,
    s.step_4_resignation_confirmed_at,
    s.step_5_end_details_confirmed_at,
    s.step_6_offboarding_payments_confirmed_at,
    s.step_7_documents_confirmed_at,
    s.step_8_unenrollment_confirmed_at,
    s.step_9_offcycle_invoice_confirmed_at,
    s.step_10_fee_and_adjustments_confirmed_at,
    s.step_11_deposit_refund_confirmed_at,
    datediff(hours, t.created_at, s.step_8_unenrollment_confirmed_at) as hours_to_unenrollment_confirmed
from
    {{ active_snapshot('eor_terminations_snapshot') }} t
left join steps s on s.eor_termination_id = t.termination_id
left join assignee a on a.user_id = t.ex_assignee_id
