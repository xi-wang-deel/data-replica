-- stg_salesforce_deel__lead_history

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as lead_history_id,
        lead_id,
        field as field_changed,
        old_value,
        new_value,
        created_date as changed_at
    from {{ source('salesforce', 'lead_history') }}
    where is_deleted = false
)

select * from final
