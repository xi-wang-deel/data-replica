-- stg_deel_engine__rule_types.sql

{{ config(
    materialized = 'view',
    unique_key = 'rule_type_id',
    schema = 'deel_engine',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as rule_type_id,
        -- Strings
        name as rule_type,
        code,
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_deel_engine_stream', 'rule_types') }}
    where "_meta/op" != 'd'
)

select *
from final
