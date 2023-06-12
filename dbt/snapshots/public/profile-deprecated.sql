{% snapshot profile_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'profile_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- This model is disabled - please refer to deel_public__profile_snapshot for new snapshot

select 
    id as profile_id,
    user_id,
    personal_team as team_id,
    last_team as last_team_id,
    last_organization_id,
    company_id,
    address_id,
    profile_type,
    name,
    first_name,
    middle_name,
    last_name,
    email,
    pic_url,
    dob,
    phone as phone_number,
    job_title,
    username,
    stripe_customer_id,
    stripe_gb_customer_id,
    signature,
    last_login,
    timezone,
    currency,
    country,
    nullif(citizen, '') as citizen_country,
    lower(kyc) as kyc,
    flags,
    
    signature_url,
    invitation_message,
    advance_approval_type,
    deel_fee_percent,
    is_eor,
    is_auto_withdraw_enabled,

    current_onboarding_step,
    current_onboarding_step_date,
    
    is_auto_pay_enabled,
    is_own_shareholder,
    employee as is_employee,
    auto_approve_withdrawal as has_auto_approve_withdrawal,
    compliance_review_confirmed as is_compliance_review_confirmed,
    compliance_review as first_time_invoice_review_status,
    company as company_data,
    data,
    dashboard,
    created_at,
    updated_at,
    archived_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'profile') }}

{% endsnapshot %}
