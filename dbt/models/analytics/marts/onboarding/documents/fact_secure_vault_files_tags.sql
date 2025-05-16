-- fact_secure_vault_files_tags.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product']
) }}

with final as (
    select
        svf.unique_key,
        svf.document_tag_id,
        svf.organization_id,
        pf.file_id,
        dt.name as document_tag_name,
        dt.description as document_tag_description,
        svf.created_at as document_tag_added_at,
        dt.created_at as document_tag_created_at
    from
        {{ ref('stg_deel_public__hris_profile_secure_vault_file_tags') }} as svf
        inner join {{ ref('stg_deel_public__document_tags') }} as dt
            on svf.document_tag_id = dt.document_tag_id
        inner join {{ ref('stg_deel_public__hris_profile_secure_vault_files') }} as pf
            on svf.hris_secure_vault_file_id = pf.hris_profile_secure_vault_file_id
)

select *
from final
