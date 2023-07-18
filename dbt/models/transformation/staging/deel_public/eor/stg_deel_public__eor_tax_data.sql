-- stg_deel_public__eor_tax_data.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as eor_tax_data_id,
        type,
        name as company_name,
        companytype as company_type,
        country,
        countryofincorporation as country_of_incorporation,
        address,
        state,
        city,
        zip,
        chapterfourstats as chapter_four_stats,
        signer,
        identificationnumber as identification_number,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'eortaxdata') }}
    where
        _fivetran_deleted = false
)

select *
from final
