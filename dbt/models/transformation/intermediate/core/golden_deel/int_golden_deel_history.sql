-- int_golden_deel_history.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'core',
    on_schema_change='append_new_columns',
    full_refresh = false,
    tags = ['daily', 'product', 'golden_deel'],
) }}


with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'current_timestamp(2)']) }} as golden_deel_history_id,
        *,
        current_timestamp(2) as observed_at
    from {{ ref('int_golden_deel') }}
)

select * from final
