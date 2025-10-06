-- stg_deel_public__work_statement_payment_policies.sql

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
        id as work_statement_payment_policy_id,
        organization_id,
        public_id,

        -- Strings
        name,
        description,
        scale,
        end_type,
        due_type,
        active_status,

        -- Numerics
        end_day,
        due_days,
        semimonthly_first_day,
        semimonthly_second_day,

        -- Booleans
        pay_before_weekends as is_pay_before_weekends,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'work_statement_payment_policies') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
