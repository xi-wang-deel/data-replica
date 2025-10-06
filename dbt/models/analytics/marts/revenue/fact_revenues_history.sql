-- fact_revenues_history.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'revenue',
    on_schema_change = 'append_new_columns',
    tags = 'weekly',
    full_refresh = false
) }}

-- Note:
-- This model is an append only for revenue.
-- The purpose of this model is for investigative purposes.
-- With historical tracking, we can see when our revenue modeling caused changes in output.
-- This table is not surfaced in ANALYTICS to avoid end-users querying at a high volume.

with final as (
    select
        *,
        current_timestamp as inserted_at
    from {{ ref('fact_revenues') }}
)

select *
from final
