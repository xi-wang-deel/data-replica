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
        country_code as legal_entity_country_code,
        experience_type
    from {{ ref('dim_payroll_entities') }}
    where payroll_legal_entity_id::int > 0 --removing negative entities from PEO. It is not real entities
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
    Below is the logic to get Third Parties mandatories for all entities in a country, from int_third_parties, and the non-mandatories at entity level, from third_party_entity_mappings
    The steps are:
     1. get the mandatory TP IDs for all entities in that country
     2. get the non- madantory TP IDs for each entity
     3. Use INTERSECT to get the TP ID || ENTITY ID in both ctes, mandatory and optional. Due to data source design, mandatory TPs could also have a record in the third_party_entity_mappings table but with different timestamps. For these cases, the created at and updated at will be the timestamps when the entity was mapped to the TP
     4. Use MINUS to get the TP ID || ENTITY ID that it is not mandatory
     5. Enrich the INTERSECT cases with fields to apply to all records in the cte
     6. Enrich the MINUS cases with fields to apply to all records in the cte
     7. Unional all records to get the whole dataset of entities IDs and their TP IDs

*/

mandatory as (
    select
        tp.third_party_id,
        pe.payroll_legal_entity_id

    from active_payroll_entities as pe
        left join third_parties as tp
            on
                pe.legal_entity_country_code = tp.third_party_country
                and tp.legal_entity_id is null
                and tp.is_mandatory_for_all_entities = true
),

optional as (
    select
        map.third_party_id,
        pe.payroll_legal_entity_id

    from active_payroll_entities as pe
        left join tp_mapping as map
            on pe.payroll_legal_entity_id = map.legal_entity_id
),

mandatory_intersect_optional as (
    select * from mandatory
    intersect
    select * from optional
),

optional_minus_mandatory as (
    select * from optional
    minus
    select * from mandatory
),

mandatory_intersect_optional_enriched as (
    select
        mio.*,
        tp.is_mandatory_for_all_entities,
        -- get the created_at and updated_at data from mapping model considering when the TP ID was mapped to the entity before being mandatory.
        coalesce(map.created_at::timestamp_ntz, tp.created_at::timestamp_ntz) as entity_mapping_created_at,
        coalesce(map.updated_at::timestamp_ntz, tp.updated_at::timestamp_ntz) as entity_mapping_updated_at
    from mandatory_intersect_optional as mio
        inner join third_parties as tp
            on
                mio.third_party_id = tp.third_party_id
                and tp.legal_entity_id is null
                and tp.is_mandatory_for_all_entities = true
        left join tp_mapping as map
            on
                mio.third_party_id = map.third_party_id
                and mio.payroll_legal_entity_id = map.legal_entity_id
),

optional_minus_mandatory_enriched as (
    select
        omm.*,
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
    select * from mandatory_intersect_optional_enriched
    union all
    select * from optional_minus_mandatory_enriched
),


final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['u.third_party_id', 'u.payroll_legal_entity_id','pe.experience_type', 'u.entity_mapping_created_at']) }}
            as unique_key,
        u.third_party_id,
        u.payroll_legal_entity_id,
        pe.organization_id,

        -- Strings
        pe.legal_entity_name,
        pe.legal_entity_country_code,
        tp.third_party_name,
        pe.experience_type,

        -- Numerics
        ce.count_entities_per_country,
        -- Booleans
        tp.is_archived,
        u.is_mandatory_for_all_entities,

        -- Booleans

        -- Dates

        -- Timestamps
        u.entity_mapping_created_at,
        u.entity_mapping_updated_at

    from unioned_results as u
        inner join active_payroll_entities as pe
            on u.payroll_legal_entity_id = pe.payroll_legal_entity_id
        inner join {{ ref('stg_deel_employment__third_parties') }} as tp
            on u.third_party_id = tp.third_party_id
        left join count_entities as ce
            on pe.legal_entity_country_code = ce.country_code
)

select *
from final
