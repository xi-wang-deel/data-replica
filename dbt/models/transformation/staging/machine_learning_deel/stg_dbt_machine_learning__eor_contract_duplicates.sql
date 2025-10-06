-- stg_dbt_machine_learning__eor_contract_duplicates.sql

{{
  config(
    materialized = 'view',
    schema = 'dbt_machine_learning',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        eor_contract_id::string as eor_contract_id,
        contract_id::string as contract_id,
        organization_id::string as organization_id,
        original_id::string as duplicate_original_eor_contract_id,

        -- Strings
        sow_employee_legal_name,
        sow_job_title,
        worker_email,
        sow_employee_legal_name_clean,
        sow_job_title_clean,

        -- Booleans
        is_original_id = false as is_duplicate,
        is_or_has_duplicates,
        is_original_id,

        -- Timestamps
        created_at,
        deel_countersign_ea_at,
        saved_at

    from {{ source('dbt_machine_learning', 'eor_duplicates') }}
)

select *
from final
