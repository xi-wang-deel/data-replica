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
        id as background_check_id,
        public_id,
        contract_oid,
        applicant_id,
        requester_id,
        background_check_account_id,
        organization_id,
        invoicing_legal_entity_id,
        invoicing_team_id,
        request_identifier,
        check_individual_item_id,
        package_id,

        -- Strings
        name,
        status,
        kind,
        provider,
        candidate_country,
        candidate_email,
        candidate_full_name,
        invitation_url,

        -- Numerics
        price_paid,

        -- Booleans

        -- Timestamps
        completed_at,
        requested_at,
        created_at,
        updated_at

        -- Semi Structured Data

    from {{ source('deel_verifications', 'background_checks') }}
    where _fivetran_deleted = false
)

select *
from final
