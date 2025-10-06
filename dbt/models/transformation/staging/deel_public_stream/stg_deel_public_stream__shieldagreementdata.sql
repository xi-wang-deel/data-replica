-- stg_deel_public_stream__shieldagreementdata

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select

        -- IDs
        id as shield_agreement_id,
        msacontractid as msa_contract_id,
        providerlegalentityid as provider_legal_entity_id,
        providerorganizationid as provider_organization_id,
        clientlegalentityid as client_legal_entity_id,
        clientorganizationid as client_organization_id,
        agreementid as agreement_id,
        providerid as provider_id,

        -- Strings

        -- Numerics
        shielded_min_termination_notice_days,

        -- Booleans
        is_auto_sign_contracts_by_provider,
        is_signed_off_platform,
        is_deel_assign,

        -- Timestamps
        last_client_invitation_sent_at,
        createdat as created_at,
        updatedat as updated_at

    from {{ source('deel_public_stream', 'shieldagreementdata_live') }}
    where "_meta/op" != 'd'
)

select *
from final
