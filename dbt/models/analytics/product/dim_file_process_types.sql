-- dim_file_process_types.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with filter_cte as (
select *,
    -- If the key matches the pattern 'msa/#####_msa.pdf', extract the 5 digits, else return NULL.
    case
    when key like 'msa/%_msa.pdf'
    then regexp_substr(key, '\\d{5}')
    end as org_id,
    -- This regex captures and returns all characters at the beginning of the string until the first "/" is encountered.
    regexp_substr(key, '^[^/]+') as process_type

from {{ ref('stg_deel_public__files') }}
)



, final as (
    select
    gp_organization_id,
    uploader_id,
    file_id,
    comment,
    content_type,
    key,
    original_file_name,
    uploader_type,
    process_type,
    updated_at,
    created_at
    from filter_cte
)

select *
from final
