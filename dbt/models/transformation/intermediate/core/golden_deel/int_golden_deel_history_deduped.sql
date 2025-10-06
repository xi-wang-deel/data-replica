-- int_golden_deel_history_deduped.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['golden_deel'],
    incremental_strategy='delete+insert',
    on_schema_change = 'sync_all_columns',
    transient = false
) }}


with base as (
    select *
    from {{ ref('int_golden_deel_history') }}
    {% if is_incremental() %} --noqa
        where observed_at >= (select coalesce(max(observed_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'observed_at::date']) }} as unique_key,
        observed_at::date as observed_date,
        * exclude (golden_deel_history_id, observed_at)
    from base
    qualify row_number() over (partition by organization_id, observed_date order by observed_at desc) = 1
)

select *
from final

