-- stg_dbt_machine_learning__contract_jobtitle_cleaned.sql

{{
  config(
    materialized = 'view',
    schema = 'dbt_machine_learning',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with base as (
    select
        -- IDs
        unique_key,
        contract_id::string as contract_id,

        -- Strings
        job_title,
        job_title_clean,
        seniority_level_clean::string as seniority_level_clean,
        job_title_clean_grouped,

        -- Numerics

        -- Booleans
        is_seniority_level_reliable,
        is_seniority_level_extracted,
        is_job_title_extracted,

        -- Timestamps
        saved_at

        -- Semi-structured data
    from {{ source('dbt_machine_learning', 'contract_jobtitle_cleaned') }}
),

final as ( -- Elijah hotfix for bad data from ML causing downstream explosion in join
    select
        unique_key,
        contract_id,
        job_title,
        job_title_clean,
        seniority_level_clean,
        job_title_clean_grouped,
        is_seniority_level_reliable,
        is_seniority_level_extracted,
        is_job_title_extracted
    from base
    where
        job_title != 'TEMP_TITLE'
        and job_title_clean != 'temptitle'
    group by all
    qualify row_number() over (partition by contract_id order by job_title asc) = 1
)

select *
from final
