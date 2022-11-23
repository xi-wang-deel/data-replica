{{ config(
    materialized = 'view',
    schema = 'dbt_salesforce',
    tags = ['salesforce']
  )
}}

select
    salesforce_accounts_id,
    organization_id,
    sf_account_id,
    sf_owner_user_id,
    sf_csm_user_id,
    sf_account_owner_name,
    sf_account_owner_email,
    sf_account_csm_name,
    sf_account_csm_email,
    name,
    type,
    website,
    phone,
    industry,
    note,
    created_at,
    _fivetran_synced,
    updated_at
from {{ active_snapshot('salesforce_accounts_snapshot') }}
