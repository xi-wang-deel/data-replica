{% snapshot eor_contract_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'eor_contract_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as eor_contract_id,
    contractid as contract_id, -- contractor?
    employeecontractid as employee_contract_id,
    employeeid as employee_profile_id,
    eorid as eor_id,
    healthplanid as health_plan_id,
    refundmethodid as refund_client_method_id,
    resignationlettertemplateid as resignation_letter_template_id,
    
    quoterequestedat as quote_requested_at,
    reject_reason as quote_rejection_reason,
    quoterespondedat as quote_responded_at,
    startdate as start_date,
    
    exclusivityend as exclusivity_end,
    employmentcountry as employment_country, 
    employmentstate as employment_state,
    firstmonthemployercost as first_month_employer_cost, 
    firstmonthsalary as first_month_salary, 
    signingbonus as signing_bonus,
    depositmonths as deposit_months,

    registered_by_icp,
    expected_registration_date,
    registered_by_icp_at,
    country_data_version_id,

    ea_review_enabled as is_ea_review_enabled,
    ea_client_reviewed_at,
    ea_request_changes_reason,

    is_foreign_currency_contract as is_fx_contract,
    
    workvisa as has_work_visa, 
    quote,
    quotestartdate as quote_start_date,
    signfees as sign_fees,
    endingtype as ending_type,
    endingadditionalinfo as ending_additional_info,
    endingapprovalstatus as ending_approval_status,
    endingapprovedat as ending_approved_at,
    enddateconfirmedat as end_date_confirmed_at,
    endingdocumentsconfirmedat as ending_documents_confirmed_at,
    endingfinalpaymentconfirmedat as ending_final_payment_confirmed_at,
    completedonboarding as completed_onboarding,
    payrolleligible as payroll_eligible,
    resignationletterattachment as resignation_letteratt_achment,
    resignationlettersignedat as resignation_letter_signed_at,
    resignationlettersignature as resignation_letter_signature,
    proof_of_work_status,
    proof_of_work_expiration_date,
    data,
    was_migrated_to_gp,

    --Health insurance enrollment dimensions
    healthallowance as health_allowance,
    healthinsuranceplanstatus as health_insurance_plan_status,
    healthinsuranceamountpaid as health_insurance_amount_paid,
    numberofdependentsonplan as number_of_dependents_on_plan,
    healthinsuranceupdateat as health_insurance_update_at,
    employeeselectedhealthplanid as employee_selected_health_plan_id,
    healthinsuranceregistrationnumber as health_insurance_registration_number,
    healthsettings as health_settings,
    healthinsuranceofferstatus as health_insurance_offer_status,
    healthallowancerealized as health_allowance_realized,
    healthinsuranceamountrealized as health_insurance_amount_realized,
    healthinsurancelastingestat as health_insurance_last_ingest_at,

    createdat as created_at, 
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'eorcontracts') }}

{% endsnapshot %}