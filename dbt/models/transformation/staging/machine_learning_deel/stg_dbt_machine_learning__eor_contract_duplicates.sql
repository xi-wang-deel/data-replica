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
        eor_contract_id,
        contract_id,
        organization_id,
        original_id as duplicate_original_eor_contract_id,

        -- Strings
        sow_employee_legal_name,
        sow_job_title,
        worker_email,
        sow_employee_legal_name_clean,
        sow_job_title_clean,

        -- Booleans
        is_duplicate_1 or is_duplicate_2 as is_duplicate,
        is_or_has_duplicates,

        -- Timestamps
        created_at,
        deel_countersign_ea_at,
        saved_at

    from {{ source('dbt_machine_learning', 'eor_duplicates') }}
)

select *
from final
