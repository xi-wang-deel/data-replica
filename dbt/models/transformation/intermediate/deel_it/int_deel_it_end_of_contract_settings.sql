-- int_deel_it_end_of_contract_settings

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with settings as (

    select
        id,
        organization_id,
        parent_product_category_group,
        contract_extend_option,
        contract_end_option
    from {{ ref('stg_deel_it_public__contract_expiry_settings') }}

),

devices as (

    select
        organization_id,
        contract_extend_option,
        contract_end_option
    from settings
    where parent_product_category_group = 'devices'

),

accessories as (

    select
        organization_id,
        contract_extend_option,
        contract_end_option
    from settings
    where parent_product_category_group = 'accessories'

),

final as (

    select
        coalesce(
            devices.organization_id,
            accessories.organization_id
        ) as organization_id,
        devices.contract_extend_option as default_contract_extend_option_devices,
        devices.contract_end_option as default_contract_end_option_devices,
        accessories.contract_extend_option as default_contract_extend_option_accessories,
        accessories.contract_end_option as default_contract_end_option_accessories
    from devices
        full outer join accessories
            on devices.organization_id = accessories.organization_id

)

select * from final
