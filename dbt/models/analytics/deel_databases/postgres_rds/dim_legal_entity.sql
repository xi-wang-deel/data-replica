-- dim_legal_entity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with final as (
    select
        legal_entity_id,
        organization_id,
        name as legal_entity_name,
        legal_type,
        registration_number,
        vat_id,
        is_deel_shield,
        country_code,
        province,
        city,
        street,
        zip,
        phone as phone_number,
        payment_method,
        is_gp_expenses_enabled,
        created_at,
        updated_at,
        deleted_at,
        row_number() over (partition by organization_id order by created_at) as sequence_number_of_entity_per_org
    from
        {{ ref('stg_deel_public__legal_entities') }}
)

select *
from final
