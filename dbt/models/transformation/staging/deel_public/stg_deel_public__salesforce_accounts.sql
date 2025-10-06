-- stg_deel_public__salesforce_accounts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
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
        account_credit_control_email as credit_control_email,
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
    from {{ source('deel_public', 'salesforceaccounts') }}
    where _fivetran_deleted = false
)

select *
from final
