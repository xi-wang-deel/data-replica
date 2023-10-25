-- provided_equipments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['daily'],
    persist_docs = {"relation": true, "columns": true}
) }}

with final as (
    select
        --IDs
        {{ dbt_utils.surrogate_key(['e.equipment_id', 'ec.equipment_contract_id']) }} as unique_key,
        e.equipment_id,
        ec.equipment_contract_id,
        f.organization_id,
        ec.contract_id,

        --Strings
        f.contract_type_group,
        f.contract_type_main,
        f.is_shielded,
        f.is_premium,
        e.type,
        e.model,
        e.serial_number,
        e.note,
        e.rejection_note,
        e.status as equipment_status,
        ec.status as equipment_contract_status,
        ec.type as equipment_contract_type,
        e.lost_notes,

        --Numerics

        -- Booleans
        e.has_modification,
        e.show_on_agreement,
        ec.is_active,

        -- Timestamps
        e.created_at,
        ec.created_at as equipment_contract_created_at,
        e.updated_at,
        e.deleted_at,
        e.lost_at
    from {{ ref('stg_deel_public__equipments') }} as e
        left join {{ ref('stg_deel_public__equipment_to_contracts') }} as etc
            on e.equipment_id = etc.equipment_id
        left join {{ ref('stg_deel_public__equipment_contracts') }} as ec
            on etc.equipment_contract_id = ec.equipment_contract_id
        left join {{ ref('fact_contracts') }} as f
            on ec.contract_id = f.contract_id
)

select * from final
