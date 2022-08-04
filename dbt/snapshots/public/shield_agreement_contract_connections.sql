{% snapshot shield_agreement_contract_connections_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'contract_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    ContractId as contract_id,
    ShieldAgreementDatumId as shield_agreement_datum_id,
    createdAt as created_at,
    updatedAt as updated_at,
    shieldDepositRequiredBeforeSign as shield_deposit_required_before_sign,
    is_deposit_required,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'shieldagreementdatumcontractconnections') }}

{% endsnapshot %}