-- stg_salesforce_deel__quotes_daily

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
        {{ dbt_utils.star(from=source('salesforce', 'quote')) }},
        current_date - 1 as partition_date
    from {{ source('salesforce', 'quote') }}
    where
        not is_deleted
        and not _fivetran_deleted
    {% if is_incremental() %}
        and current_date > (select max(a.partition_date) from {{ this }} as a) + 1 -- noqa
    {% endif %}
)

select *
from final
