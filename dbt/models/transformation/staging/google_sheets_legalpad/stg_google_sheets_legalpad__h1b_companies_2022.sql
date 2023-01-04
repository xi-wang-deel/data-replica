--stg_google_sheets_legalpad__h1b_companies_2022.sql

{{
  config(
    materialized = 'view',
    schema = 'google_sheets_legalpad',
    tags = ['legalpad']
  )
}}

with source as (
    select
        row_id as h1b_company_record_id,

        -- strings
        employer,
        city,

        -- numerics
        initial_approval as initial_approvals,
        continuing_approval as continuing_approvals,
        initial_denial as initial_denials,
        continuing_denial as continuing_denials,
        naics,
        zip,
        tax_id,

        -- dates
        fiscal_year,
        _fivetran_synced
    from {{ source('google_sheets_legalpad', 'h1b_historical_2022') }}
    )

select *
from source
