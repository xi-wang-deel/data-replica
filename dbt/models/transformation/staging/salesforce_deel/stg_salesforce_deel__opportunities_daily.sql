-- stg_salesforce_deel__opportunities_daily.sql

{{ config(
    materialized = 'table',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        *,
        current_date as partition_date
    from {{ source('salesforce', 'opportunity') }}
    where not is_deleted
        and not _fivetran_deleted
--         and current_date > (select max(partition_date) from {{ this }})
)

select *
from final
