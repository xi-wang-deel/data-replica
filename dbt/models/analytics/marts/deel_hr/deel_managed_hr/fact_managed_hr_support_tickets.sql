-- fact_managed_hr_support_tickets.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
) }}

with final as (
    select
        -- Primary Key
        managed_hr_support_ticket_id,

        -- IDs
        organization_id,
        profile_id,
        zendesk_ticket_id,
        product_activation_id,
        self_managed_ticket_id,

        -- Strings
        country_code,
        request_type,
        request_category,
        request_sub_category,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at

        -- Semi-structured data

        -- Other

    from
        {{ ref('stg_deel_managed_hr__managed_hr_support_tickets') }}
)

select *
from final
