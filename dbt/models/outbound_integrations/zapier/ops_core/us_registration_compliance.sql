-- us_registration_compliance.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with fact_us_registrations as (

    select *
    from {{ ref('fact_us_registrations') }}

),

dim_legal_entity as (

    select *
    from {{ ref('dim_legal_entity') }}

),

final as (

    select
        -- Primary Key
        reg.unique_key as us_registration_compliance_id,

        -- IDs
        reg.organization_id,
        reg.legal_entity_id,
        reg.middesk_registration_id,
        reg.middesk_registration_oid,
        le.legal_entity_uuid,

        -- Strings
        le.legal_entity_name,
        reg.middesk_registration_state,
        reg.middesk_registration_status,
        reg.city,
        reg.agency,
        reg.agency_key,
        reg.agency_label,
        reg.agency_state,
        reg.agency_status,
        reg.agency_value,
        reg.registration_url,

        -- Numerics


        -- Booleans
        reg.is_peo,
        reg.wants_foreign_reg,
        reg.wants_local_reg,
        reg.wants_sui,
        reg.wants_swh,

        -- Dates


        -- Timestamps
        reg.created_at,
        reg.updated_at,
        reg.agency_updated_at

        -- Semi-structured data


        -- Other


    from fact_us_registrations as reg
        left join dim_legal_entity as le
            on reg.legal_entity_id = le.legal_entity_id
    group by all

)

select *
from final
