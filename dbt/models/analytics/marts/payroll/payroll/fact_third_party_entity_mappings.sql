-- fact_third_party_entity_mappings.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with count_entities as (
    select
        country_code,
        count(distinct payroll_legal_entity_id) as count_entities_per_country
    from {{ ref('dim_payroll_entities') }}
    where
        is_payroll_entity_active = true
        and payroll_legal_entity_id::int > 0 --removing negative entities from PEO. It is not real entities
    group by country_code
),

active_payroll_entities as (
    select distinct
        payroll_legal_entity_id,
        organization_id,
        legal_entity_name,
        country_code as legal_entity_country_code
    from {{ ref('dim_payroll_entities') }}
    where
        is_payroll_entity_active = true
        and payroll_legal_entity_id::int > 0 --removing negative entities from PEO. It is not real entities
),

tp_mapping as (
    select *
    from {{ ref('stg_deel_employment__third_party_entity_mappings') }}
),

third_parties as (
    select *
    from {{ ref('int_third_parties') }}
    -- hotfix for dag failure. proper fix after @joao talking with dev team
    qualify row_number() over (partition by third_party_id, legal_entity_id order by created_at desc) = 1
),

/*
  business rule:
  - if tp.is_mandatory_for_all_entities = true (and tp.legal_entity_id is null) for a given country,
    then *every active entity* in that country must have that TP mapping,
    even if there is no row in the mapping table.
  - optional mappings come from the mapping table (entity-level).
*/

-- all (entity, tp) pairs mandated by country-level mandatory TPs
mandatory as (
    select
        tp.third_party_id,
        pe.payroll_legal_entity_id
    from active_payroll_entities as pe
        inner join third_parties as tp
            on
                pe.legal_entity_country_code = tp.third_party_country
                and tp.legal_entity_id is null
                and tp.is_mandatory_for_all_entities = true
),

-- all optional (entity, tp) pairs from the mapping table
optional as (
    select
        map.third_party_id,
        pe.payroll_legal_entity_id
    from active_payroll_entities as pe
        left join tp_mapping as map
            on pe.payroll_legal_entity_id = map.legal_entity_id
),

-- optional only (exclude those already covered by mandatory)
optional_minus_mandatory as (
    select * from optional
    minus
    select * from mandatory
),

-- enrich mandatory with flags/timestamps from TP (no mapping row required)
mandatory_enriched as (
    select
        m.third_party_id,
        m.payroll_legal_entity_id,
        true as is_mandatory_for_all_entities,
        tp.created_at::timestamp_ntz as entity_mapping_created_at,
        tp.updated_at::timestamp_ntz as entity_mapping_updated_at
    from mandatory as m
        inner join third_parties as tp
            on
                m.third_party_id = tp.third_party_id
                and tp.legal_entity_id is null
                and tp.is_mandatory_for_all_entities = true
),

-- enrich optional-only with mapping timestamps
optional_minus_mandatory_enriched as (
    select
        omm.third_party_id,
        omm.payroll_legal_entity_id,
        false as is_mandatory_for_all_entities,
        map.created_at::timestamp_ntz as entity_mapping_created_at,
        map.updated_at::timestamp_ntz as entity_mapping_updated_at
    from optional_minus_mandatory as omm
        inner join tp_mapping as map
            on
                omm.third_party_id = map.third_party_id
                and omm.payroll_legal_entity_id = map.legal_entity_id
),

unioned_results as (
    select * from mandatory_enriched
    union all
    select * from optional_minus_mandatory_enriched
),

experience_types as (
    select distinct
        payroll_legal_entity_id,
        experience_type
    from {{ ref('dim_payroll_settings') }}
    where is_payroll_entity_setting_active = true
),

final as (
    select
        -- Ids
        {{ dbt_utils.generate_surrogate_key(['u.third_party_id', 'u.payroll_legal_entity_id','et.experience_type']) }} as unique_key,
        u.third_party_id,
        u.payroll_legal_entity_id,
        pe.organization_id,

        -- Strings
        pe.legal_entity_name,
        pe.legal_entity_country_code,
        tp.third_party_name,
        et.experience_type,

        -- Numerics
        ce.count_entities_per_country,

        -- Booleans
        tp.is_archived,
        u.is_mandatory_for_all_entities,

        -- timestamps
        u.entity_mapping_created_at,
        u.entity_mapping_updated_at
    from unioned_results as u
        inner join active_payroll_entities as pe
            on u.payroll_legal_entity_id = pe.payroll_legal_entity_id
        inner join {{ ref('stg_deel_employment__third_parties') }} as tp
            on u.third_party_id = tp.third_party_id
        left join count_entities as ce
            on pe.legal_entity_country_code = ce.country_code
        left join experience_types as et
            on u.payroll_legal_entity_id = et.payroll_legal_entity_id
)

select *
from final
