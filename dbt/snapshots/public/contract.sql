{% snapshot contract_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'contract_id',
    strategy = 'check',
    check_cols = ['_fivetran_synced', 'client_legal_entity_id'],
  )
}}

select 
    id as contract_id,
    client_id as client_profile_id,
    creator_id as creator_profile_id,
    contractor_id as contractor_profile_id,
    team_id,
    eor_team_id,
    template_id,
    job_title_id,
    seniority_id,
    oid as contract_oid,
    name,
    state,
    job_title_name,
    contract_type,
    -- completed_at,
    case
        when status in ('in_progress', 'processing_payment', 'waiting_for_client_payment') then null
        else coalesce(completed_at, completion_date)
    end as completed_at,
    completion_date,
    
    effective_date,
    client_signed_at,
    contractor_signed_at,
    first_sign,
    status,
    
    currency,
    country,
    timezone,
    
    termination_notice_date,
    termination_notice_days,
    
    withholding_tax_percentage,
    invited_client_email,
    note,
    who_reports,
    approves,
    
    invited_contractor_email,
    may_have_equity,
    description,
    special_clause,
    client_signature,
    pdf,
    attachment,
    additional_information_reviewed_at,
    signed_completion_date,
    contractor_signature,
    is_main_income,
    country_specific_check_items_done,
    client_legal_entity_id,

    data,
    created_at,
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'contract') }}

{% endsnapshot %}