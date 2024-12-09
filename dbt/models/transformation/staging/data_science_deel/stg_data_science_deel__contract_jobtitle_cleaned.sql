-- stg_data_science_deel__contract_jobtitle_cleaned.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        contract_id,

        -- Strings
        job_title,
        job_title_clean,
        job_title_clean_grouped,
        seniority_level_clean,

        -- Numbers

        -- Booleans
        is_seniority_level_extracted,
        is_seniority_level_reliable,
        is_job_title_extracted,

        -- Timestamps
        saved_at

    -- Semi-structured
    from {{ source('data_science', 'contract_jobtitle_cleaned') }}
)

select *
from final
