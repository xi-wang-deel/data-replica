{% snapshot organizations_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'organization_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as organization_id,
    creatorid as creator_profile_id,
    name,
    extractedlegalcompanyname as extracted_legal_company_name,
    extracteddomain as extracted_domain,
    type,
    extractedname as extracted_name,
    financial_poc_full_name,
    financial_poc_email,
    canskipdeposit as can_skip_deposit,
    earlyinvoiceprocessing as has_early_invoice_processing,
    ea_review_allowed as is_ea_review_allowed,
    ea_review_default as ea_review_default_value,
    ea_redlining_allowed as is_ea_redlining_allowed,
    hris_enabled as deel_hr_enabled,
    hris_access_status_changed_at as deel_hr_access_status_changed_at,
    offboarding_fee_waived as is_offboarding_fee_waived,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'organizations') }}

{% endsnapshot %}
