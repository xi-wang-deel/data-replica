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
        organization_id,
        oid as hris_profile_oid,
        user_id,
        slack_user_id,
        vat_id,
        personal_id,
        worker_id,
        external_id,
        address_id,

        -- Strings
        first_name,
        middle_name,
        last_name,
        coalesce(preferred_first_name, first_name) as preferred_first_name,
        coalesce(preferred_last_name, last_name) as preferred_last_name,
        concat(coalesce(preferred_first_name, first_name), ' ', coalesce(preferred_last_name, last_name)) as preferred_name,
        country,
        state,
        email,
        work_email,
        nationality,
        app_experience,

        -- Dates
        date_of_birth,
        start_date,

        -- Timestamps
        created_at,
        updated_at


    from {{ source('deel_public_stream', 'hris_profiles_live') }}
    where "_meta/op" != 'd'
)

select *
from final
