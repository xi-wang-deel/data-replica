-- dim_public_files.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with regex_filter as (

    select
        *,
    case
        when key like 'msa/%_msa.pdf'
        -- this regex extracts 5 consecutive digits
        then regexp_substr(key, '\\d{5}')::int
    end as gp_organization_id,
    -- this regex captures and returns all characters at the beginning of the string until the first "/" is encountered.
    regexp_substr(key, '^[^/]+') as process_type
    from 
        {{ ref('stg_deel_public__files') }}

),

final as (

    select
        file_id,
        gp_organization_id,
        uploader_id,
        comment,
        content_type,
        key as public_file_key,
        original_file_name,
        uploader_type,
        process_type,
        updated_at,
        created_at
    from 
        regex_filter
)

select *
from final
