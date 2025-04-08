-- stg_deel_payments_admin__assignment_rules.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payments_admin',
    tags = ['hourly', 'transform'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        id as assignment_rule_id,
        assignee as assignee_user_id,

        -- Strings
        country,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at

        -- JSON
    from {{ source('deel_payments_admin', 'assignment_rules') }}
    where _fivetran_deleted = false
)

select *
from final
