{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

select

  --primary key
    id as termination_id,

  --ids
    requester_id,
    ex_assignee_id,
    eor_contract_id,
    old_termination_id,
    xstate_template_id,
    resignation_template_id,

  --strings
    prm_status,
    severance_state,
    final_invoice_type,
    pto_state,
    legal_fee_state,
    triggered_by,
    cancelled_by,
    type,
    status,

  --numerics
    severance_amount,
    pto_amount,
    legal_fee_amount,
    request_data['timeOffUsedInDays']::string as time_off_used_in_days,

  --booleans
    is_sensitive,
    ex_review_data['isCSMInputRequired']::boolean as is_csm_input_required,
    ex_review_data['isLegalInputRequired']::boolean as is_legal_input_required,
    documents_data['isEmployeeInformed']::boolean as is_employee_informed,
    
  --dates  
    desired_end_date,
    end_date,

  --timestamps
    cancelled_at,
    created_at,
    updated_at,
  
  --semi structured data 
    machine_instance,
    request_data,
    ex_review_data,
    csm_review_data,
    legal_review_data,
    resignation_data,
    end_details_data,
    documents_data,
    unenrollment_data,
    off_cycle_data,
    fee_and_adjustments_data,
    deposit_refund_data,
    request_data['timeOffUsedDaysByYear']::string as time_off_used_in_days_by_year

from {{ source('deel_eor_experience', 'termination_flows') }}
where _fivetran_deleted = false