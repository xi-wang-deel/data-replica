-- int_attribution_history_daily.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'marketing',
    tags = ['daily'],
    post_hook = ['delete from {{this}} where partition_date < current_date - 90']
) }}

with final as (
    select
        * exclude (unique_key),
        current_date as partition_date,
        current_timestamp as partition_timestamp,
        {{ dbt_utils.generate_surrogate_key(['unique_key', 'partition_date']) }} as unique_key
    from {{ ref('int_tmp_attribution') }}
    {% if is_incremental() %}
        where current_date > (select max(a.partition_date) from {{ this }} as a) -- noqa
    {% endif %}
)

select * from final
