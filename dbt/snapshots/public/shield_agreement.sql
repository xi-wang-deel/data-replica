{% snapshot shield_agreement_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'shield_agreement_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as shield_agreement_id,
    msacontractid as msa_contract_id,
    agreementid as agreement_id,
    providerid as provider_id,
    providerorganizationid as provider_organization_id,
    providerlegalentityid as provider_legal_entity_id,
    clientorganizationid as client_organization_id,
    clientlegalentityid as client_legal_entity_id,
    createdat as created_at,
    updatedat as updated_at,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'shieldagreementdata') }}

{% endsnapshot %}
