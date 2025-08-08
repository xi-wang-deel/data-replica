-- dim_customer_legal_entities_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with legal_entities as (
    select *
    from {{ ref('stg_deel_public__legal_entities') }}
),

organizations as (
    select
        organization_id,
        organization_uuid
    from {{ ref('stg_deel_public__organizations') }}
),

final as (
    select
        entity.public_id as legal_entity_id,
        org.organization_uuid as organization_id,
        entity.name as legal_entity_name,
        entity.entity_type,
        entity.street,
        entity.city,
        entity.zip,
        entity.province,
        entity.country_code,
        entity.postal_address_street,
        entity.postal_address_city,
        entity.postal_address_zip,
        entity.postal_address_province,
        entity.postal_address_country,
        entity.phone,
        entity.created_at,
        entity.updated_at
    from legal_entities as entity
        left join organizations as org
            on entity.organization_id = org.organization_id
    where entity.organization_id is not null
)

select *
from final
