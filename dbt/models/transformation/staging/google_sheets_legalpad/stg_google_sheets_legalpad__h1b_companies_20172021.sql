--stg_google_sheets_legalpad__h1b_companies_20172021.sql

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
        try_cast(initial_approvals as integer)  as initial_approvals,
        try_cast(continuing_approvals as integer) as continuing_approvals,
        try_cast(initial_denials as integer) as initial_denials,
        try_cast(continuing_denials as integer) as continuing_denials,
        try_cast(naics as integer) as naics,
        try_cast(zip as integer) as zip,
        try_cast(tax_id as integer) as tax_id,

        -- dates
        try_cast(fiscal_year as integer) as fiscal_year,
        _fivetran_synced
    from {{ source('google_sheets_legalpad', 'h1b_historical_2017_2021') }}
    )

select *
from source
