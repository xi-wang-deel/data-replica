{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    id,
    type,
    name,
    countryOfIncorporation as country_of_incorporation,
    country,
    companyType as company_type,
    -- ChapterFourStats as chapter_four_stats,
    address,
    state,
    city,
    zip,
    signer,
    IdentificationNumber as identification_number
from {{ source('postgres_rds_public', 'eortaxdata') }}
