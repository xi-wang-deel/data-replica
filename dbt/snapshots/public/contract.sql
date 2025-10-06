{% snapshot contract_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'contract_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as contract_id,
    client_id as client_profile_id,
    creator_id as creator_profile_id,
    contractor_id as contractor_profile_id,
    hris_profile_id,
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
--     completed_at,
    to_timestamp_ntz(case
        when status in ('in_progress', 'processing_payment', 'waiting_for_client_payment') then null
        else completed_at
    end) as completed_at,
    to_timestamp_ntz(completion_date) as completion_date,
    
    effective_date,
    to_timestamp_ntz(client_signed_at) as client_signed_at,
    to_timestamp_ntz(contractor_signed_at) as contractor_signed_at,
    first_sign,
    status,
    
    currency,
    country,
    timezone,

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
    to_timestamp_ntz(created_at) as created_at,
    to_timestamp_ntz(updated_at) as updated_at,
    deleted_at,
    to_timestamp_ntz(activated_at) as activated_at,
    to_timestamp_ntz(deactivated_at) as deactivated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'contract') }}
where
    {{ filter_out_test_profile_id('client_id') }} -- TODO: this should be only in one place before/after snapshot
    and {{ filter_out_test_profile_id('creator_id') }} -- TODO: this should be only in one place before/after snapshot
    and {{ filter_out_test_profile_id('contractor_id') }} -- TODO: this should be only in one place before/after snapshot
    and {{ filter_out_test_contract_id('id') }} -- TODO: this should be only in one place before/after snapshot
    and {{ filter_out_test_team_id('team_id') }} -- TODO: this should be only in one place before/after snapshot

{% endsnapshot %}