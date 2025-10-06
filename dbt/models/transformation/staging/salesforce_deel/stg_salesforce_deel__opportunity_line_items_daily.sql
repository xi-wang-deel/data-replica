-- stg_salesforce_deel__opportunity_line_items_daily.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    full_refresh = false,
    on_schema_change='append_new_columns',
    schema = 'salesforce_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        {{ dbt_utils.star(from=source('salesforce', 'opportunity_line_item')) }},
        current_date - 1 as partition_date
    from {{ source('salesforce', 'opportunity_line_item') }}
    where
        not is_deleted
        and not _fivetran_deleted
    {% if is_incremental() %}
        and current_date > (select max(partition_date) from {{ this }}) + 1 -- noqa
    {% endif %}
)

select *
from final
