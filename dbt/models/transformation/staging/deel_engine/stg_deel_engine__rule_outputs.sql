-- stg_deel_engine__rule_outputs.sql

{{ config(
    materialized = 'view',
    unique_key = 'rule_output_id',
    schema = 'deel_engine',
    tags = ['hourly']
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
        created_at,
        updated_at

    from {{ source('deel_deel_engine', 'rule_outputs') }}
    where _fivetran_deleted = false
)

select *
from final
