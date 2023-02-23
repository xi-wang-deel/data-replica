--stg_deel_mobility__subscriptions.sql

{{ config(
    materialized = "view",
    schema = "deel_mobility",
    tags = ["hourly", "transform"]
) }}

with final as (
    select
        --ids
        id as subscription_id,
        profile_id,
        contract_id,

        --strings
        ifnull(management_fee['amount']::NUMBER, 0) as management_fee_amount_usd,
        ifnull(management_fee_local_currency['amount']::NUMBER, 0) as management_fee_amount,
        management_fee_local_currency['currency']::VARCHAR as management_fee_local_currency,

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'subscriptions') }}
)

select *
from final
