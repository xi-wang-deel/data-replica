--stg_deel_public__coworking_accesses.sql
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
        id as coworking_accesses_id,
        jira_ticket_id,
        contract_id,
        public_id,
        coworking_id,
        jira_ticket_key,

        -- Strings
        vendor_type,
        jira_ticket_type,
        status,

        -- Booleans

        -- Timestamps
        created_at,
        updated_at,
        cancelled_at,
        activated_at,
        cancellation_scheduled_at,
        _fivetran_synced

    from {{ source('deel_public', 'coworking_accesses') }}
    where
        _fivetran_deleted = false
)

select *
from final
