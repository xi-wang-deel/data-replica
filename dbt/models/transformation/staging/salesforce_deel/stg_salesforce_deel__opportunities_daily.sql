-- stg_salesforce_deel__opportunities_daily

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
        *,
        current_date - 1 as partition_date
    from {{ source('salesforce', 'opportunity') }}
    where
        not is_deleted
        and not _fivetran_deleted
        and current_date > (select max(a.partition_date) from {{ this }} as a) + 1
)

select *
from final
