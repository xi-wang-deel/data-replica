{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

select
    id as profile_id,
    email,
    name,
    split_part(profile.name, ' ', 1) as first_name,
    profile_type,
    timezone,
    company is not null as has_company,
    company['city']::varchar as city,
    employee,
    profile.country as country_code_iso2,
    kyc as current_kyc,
    last_login as last_login_time

from {{ source('deel_public', 'profile') }}
