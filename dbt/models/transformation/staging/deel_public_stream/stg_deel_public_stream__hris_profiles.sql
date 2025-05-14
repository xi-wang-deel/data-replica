-- stg_deel_public_stream__hris_profiles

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
        id as hris_profile_id,

        -- IDs
        user_id,
        tax_id,
        organization_id,
        slack_user_id,
        oid as hris_profile_oid,
        vat_id,
        personal_id,
        worker_id,
        address_id,
        external_id,
        tax_residence,
        middle_name,

        -- Strings
        preferred_last_name,
        "_meta/op" as meta_op,
        preferred_first_name,
        state,
        first_name,
        work_email,
        country,
        email,
        preferred_name,
        app_experience,
        nationality,
        pic_url,
        last_name,

        -- Numerics

        -- Booleans
        is_kyc_verified,

        -- Dates
        date_of_birth,
        start_date,

        -- Timestamps

        -- Semi-structured data


        -- Other
        flow_published_at,
        updated_at,
        created_at

    from {{ source('deel_public_stream', 'hris_profiles_live') }}
    where meta_op != 'd'
)

select *
from final
