{% snapshot salesforce_accounts_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'organization_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as salesforce_accounts_id,
    organizationid as organization_id,
    accountid as sf_account_id,
    accountownerid as sf_owner_user_id,
    accountcsmid as sf_csm_user_id,
    accountownername as sf_account_owner_name,
    accountowneremail as sf_account_owner_email,
    accountcsmname as sf_account_csm_name,
    accountcsmemail as sf_account_csm_email,
    name,
    type,
    website,
    phone,
    industry,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'salesforceaccounts') }}
qualify row_number() over (partition by organization_id order by created_at desc) = 1  -- remove duplicate organization_id from manual error

{% endsnapshot %}
