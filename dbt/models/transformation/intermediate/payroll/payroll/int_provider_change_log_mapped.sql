-- int_provider_change_log_mapped.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
  )
}}

with vendor_mapping as (
    select
        home_id as deel_legal_entity_id,
        vendor_id as provider_legal_entity_id
    from {{ ref('stg_deel_payroll_processing_api__vendor_mapping_history') }}
    where home_table = 'BACKEND_LEGAL_ENTITY'
    qualify row_number() over (partition by vendor_id order by created_at desc) = 1
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['pcl.payroll_data_sync_hub_id', 'vm.deel_legal_entity_id']) }} as unique_key, --some results has one provider entity ID mapped to two Deel Legal entity ID; problem to be solved with eng team
        pcl.payroll_data_sync_hub_id,
        pcl.payroll_run_id,
        pcl.entity_id,
        pcl.provider_legal_entity_id,
        vm.deel_legal_entity_id,
        pcl.provider_employee_id,

        -- strings
        pcl.entity_name,
        pcl.provider,
        pcl.source,
        pcl.update_type,
        pcl.provider_legal_entity_name,
        pcl.provider_employee_number,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        pcl.created_at,
        pcl.provider_timestamp

    from {{ ref('stg_deel_payroll_data_sync_hub__provider_change_logs') }} as pcl
        left join vendor_mapping as vm
            on pcl.provider_legal_entity_id = vm.provider_legal_entity_id
)

select *
from final
