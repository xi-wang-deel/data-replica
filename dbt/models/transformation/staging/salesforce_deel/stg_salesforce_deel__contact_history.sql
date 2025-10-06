-- stg_salesforce_deel__contact_history

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as contact_history_id,
        contact_id,
        field as field_changed,
        old_value,
        new_value,
        created_date as changed_at
    from {{ source('salesforce', 'contact_history') }}
    where is_deleted = false
)

select * from final
