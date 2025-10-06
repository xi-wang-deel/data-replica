-- int_deel_it_item_dlm_status

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with items as (

    select id as item_id
    from {{ ref('stg_deel_it_public__items') }}

),

contracts as (

    select
        id as contract_id,
        main_item_id
    from {{ ref('stg_deel_it_public__contracts') }}

),

contract_addons as (

    select
        id as contract_addon_id,
        contract_id,
        status,
        ordered_on,
        duration,
        sub_contract_type,
        is_device_lifecycle_management
    from {{ ref('int_deel_it_contract_addons') }}

),

-- must be active and is_device_lifecycle_managment
-- if there is at least one active DLM addon then consider the device enrolled

items_to_addons as (

    select
        items.item_id,
        contract_addons.sub_contract_type,
        contract_addons.ordered_on,
        contract_addons.duration,
        coalesce(
            contract_addons.status in ('active', 'purchased') -- adds purchased to account for purchased DLM items
            and contract_addons.is_device_lifecycle_management, false
        ) as is_dlm_enrolled
    from items
        left join contracts
            on items.item_id = contracts.main_item_id
        left join contract_addons
            on contracts.contract_id = contract_addons.contract_id

),

_item_first_dlm_enrollment as (

    select
        item_id,
        is_dlm_enrolled,
        sub_contract_type as dlm_enrollment_subcontract_type,
        ordered_on as dlm_enrollment_date,
        duration as dlm_enrollment_initial_duration,
        greatest(
            duration - datediff('month', ordered_on, current_date()),
            0
        ) as dlm_remaining_months,
        row_number() over (
            partition by item_id
            order by ordered_on asc
        ) as idx_active_dlm_enrollment_asc
    from items_to_addons
    where is_dlm_enrolled

),

item_first_dlm_enrollment as (

    select
        item_id,
        is_dlm_enrolled,
        dlm_enrollment_subcontract_type,
        dlm_enrollment_date,
        dlm_enrollment_initial_duration,
        dlm_remaining_months
    from _item_first_dlm_enrollment
    where idx_active_dlm_enrollment_asc = 1

),

final as (

    select
        items.item_id,
        coalesce(
            item_first_dlm_enrollment.is_dlm_enrolled,
            false
        ) as is_dlm_enrolled,
        item_first_dlm_enrollment.dlm_enrollment_subcontract_type,
        item_first_dlm_enrollment.dlm_enrollment_date,
        item_first_dlm_enrollment.dlm_enrollment_initial_duration,
        item_first_dlm_enrollment.dlm_remaining_months
    from items
        left join item_first_dlm_enrollment
            on items.item_id = item_first_dlm_enrollment.item_id

)

select * from final
