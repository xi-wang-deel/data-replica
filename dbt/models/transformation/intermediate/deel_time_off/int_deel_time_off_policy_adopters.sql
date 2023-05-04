-- int_deel_time_off_policy_adopters.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_time_off',
    tags = ['hourly']
  )
}}

with profiles as (
    select
        pa.id,
        p.hris_profile_id,
        p.client_profile_id
    from
        {{ ref('stg_deel_time_off__policy_adopters') }} as pa
        left join {{ ref('stg_deel_time_off__profiles') }} as p
            on p.id = pa.adopter_id
    where pa.adopter_type = 'PROFILES'
),

organizations as (
    select
        pa.id,
        b.organization_id
    from
        {{ ref('stg_deel_time_off__policy_adopters') }} as pa
        left join {{ ref('base_organization') }} as b
            on b.organization_id = pa.adopter_id
    where pa.adopter_type = 'ORGANIZATION'
),

countries as (
    select
        pa.id,
        pa.adopter_id as policy_country
    from
        {{ ref('stg_deel_time_off__policy_adopters') }} as pa
    where pa.adopter_type = 'COUNTRY'
),

legal_entities as (
    select
        pa.id,
        le.legal_entity_id
    from
        {{ ref('stg_deel_time_off__policy_adopters') }} as pa
        left join {{ active_snapshot('legal_entities_snapshot') }} as le
            on le.legal_entity_id = pa.adopter_id
    where pa.adopter_type = 'LEGAL_ENTITIES'
),

final as (
    select
        pa.id,
        pa.policy_id,
        p.hris_profile_id,
        p.client_profile_id,
        o.organization_id,
        c.policy_country,
        le.legal_entity_id,
        pa.adopter_type,
        pa.created_at,
        pa.updated_at
    from
       {{ ref('stg_deel_time_off__policy_adopters') }} as pa
        left join profiles as p
            on p.id = pa.id
        left join organizations as o
            on o.id = pa.id
        left join countries as c
            on c.id = pa.id
        left join legal_entities as le
            on le.id = pa.id
)

select *
from final
