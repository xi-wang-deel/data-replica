-- gainsight_legal_entities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'gainsight',
    tags = ['gainsight'],
) }}

with countries as (
    select
        alpha_3 as country_code,
        name as entity_country
    from {{ ref('stg_seeds_countries') }}
),

organizations as (
    select
        organization_id,
        account_id
    from {{ ref('base_organization') }}
),

final as (
    select
        -- PK
        l.legal_entity_id as entity_id,
        -- IDs
        o.organization_id as related_organization_id,
        o.account_id,
        -- Strings
        l.legal_entity_name,
        l.legal_type,
        l.entity_type,
        c.entity_country,
        -- Timestamps
        l.created_at as entity_created_at,
        l.updated_at
    from {{ ref('int_legal_entity') }} as l
        inner join organizations as o
            on l.organization_id = o.organization_id
        left join countries as c
            on l.country_code = c.country_code
)

select *
from final
