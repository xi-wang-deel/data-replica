{% snapshot shield_agreement_contract_connections_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'contract_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    contractid as contract_id,
    shieldagreementdatumid as shield_agreement_datum_id,
    createdat as created_at,
    updatedat as updated_at,
    shielddepositrequiredbeforesign as shield_deposit_required_before_sign,
    is_deposit_required,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'shieldagreementdatumcontractconnections') }}
where not _fivetran_deleted
{% endsnapshot %}
