-- stg_deel_eor_experience__amendment_deposits.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly'],
  )
}}

with final as (
    select
        --primary key
        id as amendment_deposit_id,

        --ids
        amendment_flow_id,

        --numerics
        try_to_number(amount::varchar) as amount,
        try_to_number(multiplier::varchar) as multiplier,
        try_to_number(original_deposit_amount::varchar) as original_deposit_amount,

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_eor_experience_stream', 'amendment_deposits') }}
    where "_meta/op" != 'd'
)

select *
from final
