-- fivetran_connector_daily_events.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'unique_key',
    incremental_strategy = 'merge',
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily']
) }}

with final as (
    select
        cde.unique_key,
        cde.usage_date,
        cde.connector_id,
        cde.connector_name,
        cde.connector_type,
        cde.destination_name,
        cde.count_record_modifications
    from {{ ref('stg_fivetran_deel__conector_daily_events') }} as cde

    {% if is_incremental() %}
        where cde.usage_date >= (select coalesce(max(usage_date), '1900-01-01') from {{ this }})
    {% endif %}
)

select *
from final
