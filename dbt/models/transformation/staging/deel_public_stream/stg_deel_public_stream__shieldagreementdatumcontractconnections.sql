-- stg_deel_public_stream__shieldagreementdatumcontractconnections

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        contractid,
        sow_template_id,
        shieldagreementdatumid,
        client_sign_profile_id,
        client_legal_entity_id,

        -- Strings
        client_signature,
        honor_notice_period_comment,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans
        shielddepositrequiredbeforesign,
        honor_notice_period,
        is_deposit_required,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        client_signature_audit,


        -- Other
        updatedat,
        client_signed_at,
        flow_published_at,
        createdat

    from {{ source('deel_public_stream', 'shieldagreementdatumcontractconnections_live') }}
    where meta_op != 'd'
)

select *
from final
