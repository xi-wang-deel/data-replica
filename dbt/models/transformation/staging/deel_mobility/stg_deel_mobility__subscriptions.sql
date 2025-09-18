--stg_deel_mobility__subscriptions.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with source as (
    select
        * exclude (management_fee, management_fee_local_currency),
        parse_json(management_fee) as management_fee,
        parse_json(management_fee_local_currency) as management_fee_local_currency
    from {{ source('deel_mobility_stream', 'subscriptions') }}
    where "_meta/op" != 'd'
),

final as (
    select
        --ids
        id as subscription_id,
        profile_id,
        contract_id::varchar as contract_oid,

        --strings
        coalesce(management_fee['amount']::number, 0) as management_fee_amount_usd,
        case
            when management_fee_local_currency['amount']::number is null and management_fee_local_currency['currency']::varchar = 'USD'
                then management_fee['amount']::number
            else coalesce(management_fee_local_currency['amount']::number, 0)
        end as management_fee_amount,
        management_fee_local_currency['currency']::varchar as management_fee_local_currency,

        --timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from source
)

select *
from final
qualify row_number() over (partition by contract_oid order by created_at desc) = 1
