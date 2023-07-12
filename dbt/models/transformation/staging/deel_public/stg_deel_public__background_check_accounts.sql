-- stg_deel_public__background_check_accounts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as background_check_account_id,
        reason,
        provider_status,
        organization_id,
        creator_id,
        created_at,
        updated_at,
        null as deleted_at,
        status,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'background_check_accounts') }}
    where _fivetran_deleted = false
)

select *
from final
