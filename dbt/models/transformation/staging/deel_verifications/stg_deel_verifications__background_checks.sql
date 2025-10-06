-- stg_deel_verifications__background_checks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_verifications',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        bgc.id as background_check_id,
        bgc.public_id,
        bgc.contract_oid,
        bgc.applicant_id,
        bgc.requester_id,
        bgc.background_check_account_id,
        bgc.organization_id,
        bgc.invoicing_legal_entity_id,
        bgc.invoicing_team_id,
        bgc.request_identifier,
        bgc.check_individual_item_id,
        bgc.package_id,

        -- Strings
        bgc.name,
        bgc.status,
        bgc.kind,
        bgc.provider,
        bgc.candidate_country,
        bgc.candidate_email,
        bgc.candidate_full_name,
        bgc.invitation_url,
        parse_json(bgc.response::varchar)['status']::string as third_party_status,
        parse_json(bgc.response::varchar)['result']::string as result,

        -- Numerics
        bgc.price_paid::number as price_paid,
        -- Booleans

        -- Timestamps
        bgc.completed_at::timestamptz as completed_at,
        bgc.requested_at::timestamptz as requested_at,
        parse_json(bgc.response::varchar)['approvedAt']::timestamp_ntz as approved_at,
        bgc.created_at::timestamptz as created_at,
        bgc.updated_at::timestamptz as updated_at

        -- Semi Structured Data

    from {{ source('deel_verifications_stream', 'background_checks') }} as bgc
    where bgc."_meta/op" != 'd'
)

select *
from final
