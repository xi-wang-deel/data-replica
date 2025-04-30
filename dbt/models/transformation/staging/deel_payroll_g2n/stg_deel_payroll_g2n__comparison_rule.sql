-- stg_deel_payroll_g2n__comparison_rule.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'comparison_rule_id',
    tags = ['hourly']
) }}

with final as (
    select

        -- IDs
        id as comparison_rule_id,
        comparison_id,

        -- Strings
        regexp_replace(source_formula, '[{}]', '') as source_field,
        regexp_replace(target_formula, '[{}]', '') as target_field,

        -- Numerics

        -- Booleans
        is_matcher,

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_g2n', 'comparison_rule') }}
    where _fivetran_deleted = false
)

select *
from final
