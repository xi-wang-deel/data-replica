-- outbound_salesforce_legal_entities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    tags = ['daily'],
) }}

with organizations as (
    select * from {{ ref('base_organization') }}
),

legal_entities as (
    select * from {{ ref('int_legal_entity') }}
),

final as (
    select
        o.organization_id,
        o.account_id,
        l.legal_entity_id,
        l.legal_entity_name,
        l.legal_type,
        l.entity_type,
        l.country_code,
        l.street,
        l.created_at as entity_created_at,
        current_timestamp as updated_at
    from
        legal_entities as l
        inner join organizations as o
            on l.organization_id = o.organization_id
)

select * from final
