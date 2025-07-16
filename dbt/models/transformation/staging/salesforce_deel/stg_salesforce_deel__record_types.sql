-- stg_salesforce_deel__record_types

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as record_type_id,

        -- Strings
        lower(name) as record_type,
        lower(sobject_type) as record_type_sobject_type,

        -- Booleans
        is_active as is_active_record_type,
       
        -- Timestamps
        created_date as created_at

    from {{ source('salesforce', 'record_type') }}
    where
        not _fivetran_deleted
)

select * from final
