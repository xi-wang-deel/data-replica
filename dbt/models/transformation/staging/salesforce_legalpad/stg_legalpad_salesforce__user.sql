--stg_legalpad_salesforce__user.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
    -- IDs
        id as user_id,
        profile_id,

        -- Strings
        first_name,
        last_name,
        name,
        company_name,
        division,
        department,
        title,
        email,
        alias,
        user_type,
        account_executive_c,
        deel_email_c,

        -- Booleans
        immigration_attorney_c as is_imm_att,
        immigration_specialist_c as is_imm_spec,

        -- Dates
        last_login_date,
        created_date
    from {{ source('salesforce_legalpad', 'user') }}
    where _fivetran_deleted = false
    )
select
    *
from
    source