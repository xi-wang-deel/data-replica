{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

select
    -- IDs
    id as profile_id,

    -- Strings
    email,
    name,
    split_part(name, ' ', 1) as first_name,
    profile_type,
    timezone,
    country as country_code_iso2,
    kyc as current_kyc,
    company['city']::text as city,
    company['type']::text as company_type,
    company['country']::text as company_country,
    company['personal']['taxResidence']::text as company_personal_tax_residence,
    company['personal']['citizen']::text as company_personal_citizen,

    -- Numerics

    -- Booleans
    is_eor,
    employee as is_employee,
    company is not null as has_company,
    _fivetran_deleted,

    -- Dates

    -- Timestamps
    last_login as last_login_time

    -- Semi-structured data

from {{ source('deel_public', 'profile') }}
