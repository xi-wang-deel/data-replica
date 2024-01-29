-- stg_deel_engine__rules.sql

{{ config(
    materialized = 'view',
    unique_key = 'rule_id',
    schema = 'deel_engine',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as rule_id,
        type_id,
        last_updated_by_id,
        -- Strings
        name as rule_name,
        country_code,
        currency,
        status,
        -- Numerics
        version,
        -- Booleans
        is_latest_version,
        is_migrated_to_engine,
        -- Timestamps
        created_at,
        updated_at,
        activated_at,
        archived_at,
        effective_date as effective_at,
        -- Semi-structured data
        user_types,
        region_codes,
        notes
    from {{ source('deel_deel_engine', 'rules') }}
    where _fivetran_deleted = false
)

select *
from final
