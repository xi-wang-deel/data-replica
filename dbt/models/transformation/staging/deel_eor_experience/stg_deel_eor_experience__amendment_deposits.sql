-- stg_deel_eor_experience__amendment_deposits.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with final as (
    select
        --primary key
        id as amendment_deposit_id,

        --ids
        amendment_flow_id,

        --numerics
        amount,
        multiplier,
        original_deposit_amount,

        --timestamps
        created_at,
        updated_at

    from {{ source('deel_eor_experience', 'amendment_deposits') }}
    where _fivetran_deleted = false
)

select *
from final
