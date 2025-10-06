--base_revenue_landing.sql
{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'revenue',
    on_schema_change = 'append_new_columns',
    tags = 'daily',
    full_refresh = false
) }}

with final as (
    select
        *,
        current_date - 1 as partition_date
    from {{ ref('int_ic_revenue_landing') }}
    {% if is_incremental() %}
        where current_date > (select max(partition_date) from {{ this }}) + 1
    {% endif %}

    union all

    select
        *,
        current_date - 1 as partition_date
    from {{ ref('int_eor_revenue_landing') }}
    {% if is_incremental() %}
        where current_date > (select max(partition_date) from {{ this }}) + 1
    {% endif %}

    union all

    select
        *,
        current_date - 1 as partition_date
    from {{ ref('int_gp_revenue_landing') }}
    {% if is_incremental() %}
        where current_date > (select max(partition_date) from {{ this }}) + 1
    {% endif %}
)

select *
from final
