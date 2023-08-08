-- stg_deel_public__repayments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as repayment_id,
        advanceid as advance_id,
        advance_external_repayment_id,
        lefttopay as left_to_pay,
        rates as currency_rates,
        createdat as created_at,
        updatedat as updated_at
    from {{ source('deel_public', 'repayments') }}
    where
        _fivetran_deleted = false
        and deletedat is null
)

select *
from final
