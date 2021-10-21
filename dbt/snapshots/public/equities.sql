{% snapshot equities_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'equity_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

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
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from
     {{ source('postgres_rds_public', 'equities')}}

{% endsnapshot %}