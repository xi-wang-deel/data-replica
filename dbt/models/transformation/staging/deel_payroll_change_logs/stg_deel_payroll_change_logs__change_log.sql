-- stg_deel_payroll_change_logs__change_log.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payroll_change_logs',
    tags = ['daily']
  )
}}

-- to get the timestamp of the last time the change was checked by a PRM
with final as (
    select
        -- IDs
        id as change_log_id,
        legal_entity_id,
        employee_contract_oid,
        data_point_id,
        sync_user_id,

        -- Strings
        legal_entity_name,
        country as employment_country_code,
        status,
        old_value,
        new_value,
        employee_legal_name,

        -- Numerics
        -- Booleans
        is_checked_by_prm,
        is_important,
        iff(sync_user_id = '-54322', true, false) as is_integrated_api,

        -- Dates
        -- Timestamps
        created_at,
        audit_timestamp_clk as audit_clk_at,
        updated_at,
        sync_updated_at,
        effective_date as effective_at

        -- Semi-structured data

    from {{ source('deel_payroll_change_logs', 'change_log') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_entity_id('legal_entity_id') }}

)

select *
from final
