{% snapshot shielded_contracts_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'contract_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    contractid as contract_id,
    shieldagreementdatumid as shield_agreement_datum_id,
    shielddepositrequiredbeforesign as is_shield_deposit_required_before_sign,
    createdat as created_at,
    updatedat as updated_at,
    null::timestamp as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    _fivetran_id
from
    {{ source('deel_public', 'shieldagreementdatumcontractconnections') }}
where not _fivetran_deleted
{% endsnapshot %}
