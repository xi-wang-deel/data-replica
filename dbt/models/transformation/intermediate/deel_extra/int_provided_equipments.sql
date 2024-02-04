-- int_provided_equipments.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'deel_extra',
    tags = ['daily']
) }}

-- 1 equipment can have multiple usages and equipment contracts, we are only concerned about the latest active one
with equipment_usages_and_contracts as (
    select
        eu.equipment_usage_id,
        eu.equipment_id,
        eu.is_modification,
        eu.show_on_agreement,
        eu.status as equipment_usage_status,
        eu.created_at as equipment_usage_created_at,
        eu.ended_at as equipment_usage_ended_at,
        ec.equipment_contract_id,
        ec.contract_id,
        ec.is_active as is_equipment_contract_active,
        ec.status as equipment_contract_status,
        ec.worker_type,
        ec.created_at as equipment_contract_created_at,
        ec.effective_date as equipment_contract_effective_date
    from {{ ref('stg_deel_public__equipment_usages') }} as eu
        left join {{ ref('stg_deel_public__equipment_usages_to_contracts') }} as euc
            on eu.equipment_usage_id = euc.equipment_usage_id
        left join {{ ref('stg_deel_public__equipment_contracts') }} as ec
            on euc.equipment_contract_id = ec.equipment_contract_id
    where ec.type = 'main' and ec.is_active
    qualify row_number() over (partition by eu.equipment_usage_id order by eu.created_at desc) = 1
),

final as (

    select
        --IDs
        e.equipment_id,
        e.public_id,
        e.organization_id,
        e.client_id,
        e.device_id,
        euc.contract_id,

        --Strings
        e.type,
        e.type_other,
        e.model,
        e.serial_number,
        e.note,
        e.status,
        e.lost_notes,
        e.kept_notes,
        euc.equipment_usage_status,
        euc.equipment_contract_status,
        euc.worker_type,

        -- Booleans
        e.is_serial_generated,
        iff(current_date between euc.equipment_usage_created_at and coalesce(euc.equipment_usage_ended_at, current_date), true, false)
            as is_provided_equipment_active,
        euc.is_equipment_contract_active,
        euc.is_modification,
        euc.show_on_agreement,

        -- Timestamps
        e.created_at,
        e.updated_at,
        e.lost_at,
        e.kept_at,
        euc.equipment_usage_created_at,
        euc.equipment_usage_ended_at,
        euc.equipment_contract_created_at,
        euc.equipment_contract_effective_date


    from {{ ref('stg_deel_public__equipments') }} as e
        left join equipment_usages_and_contracts as euc
            on e.equipment_id = euc.equipment_id
    qualify row_number() over (partition by e.equipment_id order by euc.equipment_contract_created_at desc) = 1
)

select *
from final
