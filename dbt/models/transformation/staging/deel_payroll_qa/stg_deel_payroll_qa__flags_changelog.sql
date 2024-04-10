-- stg_deel_payroll_qa__flags_changelog.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payroll_qa',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as flag_changelog_id,
        flag_id,
        public_id,
        user_id,

        -- Strings
        action,
        message,
        user_name,

        -- Numerics
        -- Booleans
        is_external,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_qa', 'flags_changelog') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
