-- int_google_sheets_h1b_companies_by_year.sql

{{
  config(
    materialized = 'view',
    schema = 'mobility',
    unique_key = 'h1b_company_record_id',
    tags = ['legalpad']
  )
}}

with union_data as (
    select
        h1b_company_record_id,
        employer,
        city,
        initial_approvals,
        continuing_approvals,
        initial_denials,
        continuing_denials,
        naics,
        zip,
        tax_id,
        fiscal_year,
        _fivetran_synced
    from
        {{ ref("stg_google_sheets_legalpad__h1b_companies_20172021") }}

    union

    select
        h1b_company_record_id,
        employer,
        city,
        initial_approvals,
        continuing_approvals,
        initial_denials,
        continuing_denials,
        naics,
        zip,
        tax_id,
        fiscal_year,
        _fivetran_synced
    from
        {{ ref("stg_google_sheets_legalpad__h1b_companies_2022") }}
)

select *
from union_data
order by h1b_company_record_id asc
