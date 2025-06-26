-- stg_deel_public__equity_payroll_cycles

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as equity_payroll_cycle_id,
        public_id,

        -- Strings
        period,
        status,

        -- Timestamps
        updated_at,
        created_at

    from {{ source('deel_public', 'equity_payroll_cycles') }}
    where _fivetran_deleted = false
)

select *
from final
