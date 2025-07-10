-- int_contract_addresses

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with final as (
    select
        cm.contract_address_id,
        cm.address_id,
        cm.contract_id,
        a.country,
        a.street,
        a.city,
        a.state,
        a.zip,
        a.created_at,
        a.updated_at

    from {{ ref('stg_deel_public__contract_addresses') }} as cm
        left join {{ ref('stg_deel_public__addresses') }} as a
            on cm.address_id = a.address_id
)

select *
from final
