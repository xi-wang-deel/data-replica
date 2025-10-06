-- stg_api__mastertax_company_tax.sql

{{
  config(
    materialized = 'table',
    schema = 'api',
    tags = ['daily']
  )
}}

/*
    this table has dedup created in the ingestion in snowflake and need some transformation to get rid of them;
    there is no natural unique_key, and the UK should be generated using the original dimensions "reporting_payroll" and "tax_code";
    the ingestion could replicate rows and the most recent data for "reporting_payroll" and "tax_code" should be fetched;
    there are few cases that are multiple records with same "_audit_created_date" (ingestion date) with no difference between the rows;
    to force determinism and to fetch the same result, I am using hash() function to use in dedup.
 */

with transforming_datasource as (
    select
        reporting_payroll as legal_entity_id,
        cpny_name as legal_entity_name,
        tax_code,
        tax_desc as tax_name,
        tax_status,
        case --logic based in the discussion with data owner Saumil Sharma
            when ein = 'Applied For' then null
            else ein
        end as ein,
        ein_type,
        file_name,
        to_decimal(rate / 100, 12, 6) as tax_rate,
        substr(file_name, 23, 10)::date as reporting_date,
        _audit_created_date::timestamp_ntz as data_ingested_at
    from {{ source('api', 'mastertax_company_tax') }}
),

generate_unique_key_and_hash as (
    select
        *,
        to_char(hash(legal_entity_id, tax_code, data_ingested_at, file_name)) as hash_id, -- deterministic hash to be used in dedup downstream; dedup created due to ingestion in snowflake
        {{ dbt_utils.generate_surrogate_key(['legal_entity_id', 'tax_code']) }} as unique_key -- table UK
    from transforming_datasource
),

dedup as (
    select *
    from generate_unique_key_and_hash
    qualify row_number() over (partition by unique_key order by data_ingested_at desc, hash_id desc) = 1
),

final as (
    select
        -- IDs
        unique_key,
        legal_entity_id,

        -- strings
        legal_entity_name,
        tax_code,
        tax_name,
        tax_status,
        ein,
        ein_type,
        file_name,

        -- numerics
        tax_rate,

        -- booleans

        -- dates
        reporting_date,

        -- timestamps
        data_ingested_at


        -- Semi-structured data
    from dedup

)

select *
from final
