-- int_contract_addresses.sql

{{ config(
    materialized = "table",
    schema = 'contracts',
    tags = ['hourly']
) }}

with contract_address_mapping as (

    select

        contract_address_id,
        contract_id,
        address_id

    from {{ ref('stg_deel_public__contract_addresses') }} 
),

address as (

    select

        address_id, 
        street,
        city,
        state,
        zip 

    from {{ ref('stg_deel_public__addresses') }} 
),

final as (

    select

        cm.contract_address_id,
        cm.address_id,
        cm.contract_id, 
        a.street,
        a.city,
        a.state,
        a.zip

    from contract_address_mapping as cm
    left join address as a on a.address_id = cm.address_id
)

select * 
from final
