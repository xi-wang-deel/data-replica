-- stg_deel_public__shield_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        contractid as contract_id,
        shieldagreementdatumid as shield_agreement_datum_id,

        -- Strings
        client_signature,

        -- Numerics

        -- Booleans
        shielddepositrequiredbeforesign as is_shield_deposit_required_before_sign,
        is_deposit_required,

        -- Timestamps
        client_signed_at,
        updatedat as updated_at,
        createdat as created_at,
        null as deleted_at,
        _fivetran_synced as fivetran_synced_at

        -- Semi-structured data
        -- client_signature_audit (this is a json we do not need at the moment and so we shouldn't carry downstream
        -- to not increase runtime

    from {{ source('deel_public', 'shieldagreementdatumcontractconnections') }}
    where _fivetran_deleted = false
)

select *
from final
qualify row_number() over (partition by contract_id order by fivetran_synced_at desc) = 1
