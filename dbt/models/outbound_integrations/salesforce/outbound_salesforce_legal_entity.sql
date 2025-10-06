-- outbound_salesforce_legal_entity.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'legal_entity_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = "append_new_columns",
    tags = ['salesforce'],
) }}

with organizations as (
    select * from {{ ref('base_organization') }}
),

countries as (
    select * from {{ ref('stg_seeds_countries') }}
),

legal_entities as (
    select *
    from {{ ref('int_legal_entity') }}
    {% if is_incremental() %} --noqa
        where updated_at >= (select max(updated_at) from {{ this }})
    {% endif %}
),

final as (
    select
        -- IDs
        o.organization_id,
        o.account_id,
        l.legal_entity_id,

        -- Strings
        l.legal_entity_name,
        l.legal_type,
        l.entity_type,
        coalesce(c.alpha_2, l.country_code) as country_code,
        l.street,
        to_varchar(l.created_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as entity_created_at_str,

        -- Timestamps
        l.created_at as entity_created_at,
        l.updated_at
    from
        legal_entities as l
        inner join organizations as o
            on l.organization_id = o.organization_id
        left join countries as c
            on l.country_code = c.alpha_3
)

select * from final
