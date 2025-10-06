-- stg_dbt_manifest_deel__metadata.sql

{{ config(
    materialized = 'view',
    schema = 'dbt_manifest_deel',
    tags = ['dbt_manifest']
) }}

with final as (
    select
        -- IDs
        invocation_id,
        user_id,
        project_id,

        -- Strings
        project_name,
        adapter_type,
        dbt_schema_version,
        dbt_version,
        env,

        -- Numbers

        -- Booleans

        -- Timestamps
        generated_at

        -- Semi-structured data

    from {{ ref('base_dbt_manifest_deel__metadata') }}
)

select * from final
