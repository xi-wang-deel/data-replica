-- stg_deel_public__gp_contract_data_changes.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as gp_contract_data_changes_id,
        contract_id,

        -- Strings
        scope,
        expected_payroll_event_reference,
        processed_in_payroll_event_id,
        created_by,
        deleted_by,

        -- Numerics

        -- Booleans
        is_backdated_change,
        is_initial,

        -- Dates
        effective_date,

        -- Timestamps

        created_at

        -- Semi-structured data

    from {{ source('deel_public', 'gp_contract_data_changes') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
        and archived_at is null
)

select *
from final
