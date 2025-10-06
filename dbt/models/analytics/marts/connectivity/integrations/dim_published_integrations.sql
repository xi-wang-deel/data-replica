-- dim_published_integrations

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

with published_apps as (

    select
        integration_schema_id,
        created_at as published_at
    from {{ ref('stg_deel_integrations__integration_versions') }}
    where version_status = 'published'
    qualify row_number() over (  -- take last version
        partition by integration_schema_id
        order by created_at desc
    ) = 1

),

schemas as (

    select
        integration_schema_id,
        organization_id,
        integration_name,
        built_by
    from {{ ref('stg_deel_integrations__integration_schemas') }}

),

final as (

    select
        published_apps.integration_schema_id,
        schemas.organization_id,
        schemas.integration_name,
        schemas.built_by,
        published_apps.published_at
    from published_apps
        inner join schemas
            on published_apps.integration_schema_id = schemas.integration_schema_id

)

select *
from final
