-- stg_salesforce_deel__accounts_daily.sql

{{ config(
    materialized = 'table',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

-- TODO: Add full_refresh = false once the table has been built on prod

with final as (
    select
        *,
        current_date as partition_date
    from {{ source('salesforce', 'account') }}
    where not is_deleted
--         and current_date > (select max(partition_date) from {{ this }})
)

select * from final
