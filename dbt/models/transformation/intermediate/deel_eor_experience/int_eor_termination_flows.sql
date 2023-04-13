{{
  config(
    materialized = 'table',
    unique_key = 'termination_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with termination_statuses as (
    select
        tfs.termination_flow_id,
        array_agg(ts.friendly_name) as current_statuses_array
    from {{ ref('stg_deel_eor_experience__termination_flow_status') }} tfs
    left join {{ ref('stg_deel_eor_experience__termination_statuses') }} ts on ts.status_id = tfs.termination_status_id
    group by 1
)

select

  --primary key
    tf.termination_id,

  --ids
    tf.requester_id,
    tf.ex_assignee_id,
    tf.eor_contract_id,
    tf.old_termination_id,
    tf.xstate_template_id,
    tf.resignation_template_id,

  --strings
    tf.prm_status,
    tf.severance_state,
    tf.final_invoice_type,
    tf.pto_state,
    tf.legal_fee_state,
    tf.triggered_by,
    tf.cancelled_by,
    tf.type,
    tf.status,
    tf.csm_review_step__status,
    tf.legal_review_step__status,
    tf.deposit_refund_step__status,
    tf.end_details_step__status,
    tf.documents_step__status,
    tf.legal_review_step__severance_type,
    tf.request_step__reason,
    tf.request_step__reason_detail,
    tf.request_step__severance_type,
    u.email as ex_assignee_email,

  --numerics
    tf.severance_amount,
    tf.pto_amount,
    tf.legal_fee_amount,
    tf.time_off_used_in_days,
    tf.request_step__severance_amount,

  --booleans
    tf.is_sensitive,
    tf.ex_review_step__is_csm_input_required,
    tf.ex_review_step__is_legal_input_required,
    tf.documents_step__is_employee_informed,
    tf.is_migrated,
    tf.offboarding_payments_step__is_severance_confirmed,

  --dates
    tf.desired_end_date,
    tf.end_date,

  --timestamps
    tf.cancelled_at,
    tf.created_at,
    tf.updated_at,
    tf.request_step__confirmed_at,
    tf.ex_review_step__confirmed_at,
    tf.csm_review_step__confirmed_at,
    tf.legal_review_step__confirmed_at,
    tf.resignation_step__confirmed_at,
    tf.end_details_step__confirmed_at,
    tf.offboarding_payments_step__confirmed_at,
    tf.documents_step__confirmed_at,
    tf.unenrollment_step__confirmed_at,
    tf.off_cycle_step__confirmed_at,
    tf.fee_and_adjustments_step__confirmed_at,
    tf.deposit_refund_step__confirmed_at,

  --semi structured data
    tf.request_step__time_off_used_in_days_by_year,
    ts.current_statuses_array

from {{ ref('stg_deel_eor_experience__termination_flows') }} tf
left join {{ ref('stg_deel_public__users') }} u
    on u.user_id = tf.ex_assignee_id
left join termination_statuses ts
    on ts.termination_flow_id = tf.termination_id