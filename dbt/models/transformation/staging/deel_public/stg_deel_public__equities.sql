-- stg_deel_public__equities.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as equity_id,
        clientid as client_profile_id,
        contractorid as contractor_profile_id,
        contractid as contract_id,
        entityid as team_id,
        legalentityid as legal_entity_id,
        entityname as entity_name,
        name as name,
        currency as currency,
        amount as amount,
        stocksnumber as stocks_number,
        vestingstartedat as vesting_started_at,
        vestingtotalmonths as vesting_total_months,
        vestingcliffmonths as vesting_cliff_months,
        status as status,
        grantedat as granted_at,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'equities') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
