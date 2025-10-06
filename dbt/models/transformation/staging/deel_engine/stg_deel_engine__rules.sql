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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        activated_at::timestamp_tz as activated_at,
        archived_at::timestamp_tz as archived_at,
        effective_date::timestamp_tz as effective_at,
        -- Semi-structured data
        {{ fivetran_estuary_variant_mapping('user_types') }} as user_types,
        parse_json(region_codes::varchar) as region_codes,
        parse_json(notes::varchar) as notes
    from {{ source('deel_deel_engine_stream', 'rules') }}
    where "_meta/op" != 'd'
)

select *
from final
