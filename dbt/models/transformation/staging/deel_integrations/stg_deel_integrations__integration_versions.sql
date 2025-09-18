-- stg_deel_integrations__integration_versions

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id as version_id,
        schema_id as integration_schema_id,
        created_by as created_by_user_id,

        -- Strings
        version,
        lower(status) as version_status,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_integrations', 'integration_versions') }}
    where _fivetran_deleted = false

)

select * from final
