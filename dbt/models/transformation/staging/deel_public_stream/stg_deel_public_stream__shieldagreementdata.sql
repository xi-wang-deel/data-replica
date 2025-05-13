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
        -- Primary Key
        id as shieldagreementdata_id,

        -- IDs
        supporting_legal_document_id,
        msacontractid,
        providerlegalentityid,
        providerorganizationid,
        contractor_agreement_template_id,
        clientorganizationid,
        agreementid,
        providerid,
        clientlegalentityid,
        is_auto_sign_contracts_by_provider,

        -- Strings
        "_meta/op" as meta_op,

        -- Numerics
        shielded_min_termination_notice_days,
        invoicing_version,

        -- Booleans
        is_signed_off_platform,
        is_deel_assign,
        is_auto_created,

        -- Dates

        -- Timestamps

        -- Semi-structured data


        -- Other
        flow_published_at,
        updatedat,
        last_client_invitation_sent_at,
        createdat

    from {{ source('deel_public_stream', 'shieldagreementdata_live') }}
    where meta_op != 'd'
)

select *
from final
