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
        contract_id::varchar as contract_oid,

        --strings
        ifnull(management_fee['amount']::NUMBER, 0) as management_fee_amount_usd,
        case
            when management_fee_local_currency['amount']::NUMBER is null and management_fee_local_currency['currency']::VARCHAR = 'USD'
                then management_fee['amount']::NUMBER
            else ifnull(management_fee_local_currency['amount']::NUMBER, 0)
        end as management_fee_amount,
        management_fee_local_currency['currency']::VARCHAR as management_fee_local_currency,

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_mobility', 'subscriptions') }}
)

select *
from final
