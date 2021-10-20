{% snapshot salesforce_accounts_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'salesforce_accounts_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as salesforce_accounts_id,
    OrganizationId as organization_id,
    accountId as sf_account_id,
    accountOwnerId as sf_owner_user_id,
    accountCSMId as sf_csm_user_id,
    accountOwnerName as sf_account_owner_name,
    accountOwnerEmail as sf_account_owner_email,
    accountCSMName as sf_account_csm_name,
    accountCSMEmail as sf_account_csm_email,
    name,
    type,
    website,
    phone,
    industry,
    createdAt as created_at,
    updatedAt as updated_at,
    deletedAt as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_public', 'salesforceaccounts') }}
qualify ROW_NUMBER() over (partition by organization_id order by created_at desc) = 1  -- remove duplicate organization_id from manual error

{% endsnapshot %}
