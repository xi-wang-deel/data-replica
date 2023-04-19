-- stg_deel_public__hris_profiles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    id as hris_profile_id,
    organization_id,
    oid,
    user_id,
    first_name,
    middle_name,
    last_name,
    country,
    state,
    email,
    work_email,
    nationality,
    created_at,
    updated_at,
    slack_user_id,
    start_date,
    _fivetran_deleted,
    _fivetran_synced
from {{ active_snapshot('deel_public__hris_profiles_snapshot') }}
