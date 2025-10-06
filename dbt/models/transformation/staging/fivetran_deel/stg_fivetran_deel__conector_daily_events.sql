-- stg_fivetran_deel__conector_daily_events.sql

{{
  config(
    materialized = 'view',
    schema = 'fivetran_deel',
    tags = ['fivetran']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_day', 'connector_id', 'destination_id']) }} as unique_key,
        date_day as usage_date,
        connector_id,
        connector_name,
        connector_type,
        destination_id,
        destination_name,
        count_record_modifications
    from {{ source('fivetran_log_fivetran_platform', 'fivetran_platform__connector_daily_events') }}
)

select *
from final
