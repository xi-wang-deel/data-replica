-- dim_customer_legal_entities_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd'],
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
        entity.legal_entity_id,
        entity.public_id,
        entity.organization_id,
        org.organization_uuid,
        entity.name,
        entity.entity_type,
        entity.legal_entity_country,
        entity.country_code,
        entity.province,
        entity.city,
        entity.street,
        entity.zip,
        entity.address,
        entity.registration_address,
        entity.postal_address,
        entity.postal_address_country,
        entity.postal_address_province,
        entity.postal_address_city,
        entity.postal_address_street,
        entity.postal_address_zip,
        entity.phone,
        entity.created_at,
        entity.updated_at
    from legal_entities as entity
        left join organizations as org
            on entity.organization_id = org.organization_id
)

select *
from final
