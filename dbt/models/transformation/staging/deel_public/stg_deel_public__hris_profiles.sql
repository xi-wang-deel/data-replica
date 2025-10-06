-- stg_deel_public__hris_profiles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as hris_profile_id,
        organization_id,
        oid as hris_profile_oid,
        user_id,
        slack_user_id,
        worker_id,
        null::number as zavvy_company_user_id,
        external_id,
        address_id,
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
        date_of_birth,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        start_date,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'hris_profiles') }}
    where "_meta/op" != 'd'
)

select *
from final
