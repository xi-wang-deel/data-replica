{% snapshot salesforce_accounts_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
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
    _fivetran_synced,
    null::text as note
from
    {{ source('deel_public', 'salesforceaccounts') }}
qualify row_number() over (partition by organization_id order by created_at desc) = 1  -- remove duplicate organization_id from manual error

-- If an org_id gets updated for a given id, the existing record as deleteed
union all
select
    a.salesforce_accounts_id,
    a.organization_id,
    a.sf_account_id,
    a.sf_owner_user_id,
    a.sf_csm_user_id,
    a.sf_account_owner_name,
    a.sf_account_owner_email,
    a.sf_account_csm_name,
    a.sf_account_csm_email,
    a.name,
    a.type,
    a.website,
    a.phone,
    a.industry,
    a.created_at,
    a.updated_at,
    a.deleted_at,
    true as _fivetran_deleted,
    current_timestamp as _fivetran_synced,
    'org_id update' as note
from
    {{ this }} a
where
    a.dbt_valid_to is null
    and a._fivetran_deleted = false
    and not exists (select 1 as v from {{ source('deel_public', 'salesforceaccounts') }} r where r.organizationid = a.organization_id)

{% endsnapshot %}
