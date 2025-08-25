-- stg_deel_engine__rule_outputs

{{ config(
    materialized = 'view',
    unique_key = 'rule_output_id',
    schema = 'deel_engine',
    tags = ['hourly','test-tag']
) }}

with final as (
    select
        -- IDs
        id as rule_output_id,
        definition_id,
        parent_id,
        rule_id,
        formula_id,

        -- Strings
        unit,
        replace(value, '"', '') as rule_output_value,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_deel_engine_stream', 'rule_outputs') }}
    where "_meta/op" != 'd'
)

select *
from final
