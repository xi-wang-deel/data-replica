-- stg_salesforce_deel__opportunity_contact_roles.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as opportunity_contact_role_id,
        opportunity_id,
        contact_id,
        role,
        is_primary,
        created_date as created_at,
        last_modified_date as last_modified_at

    from -- raw.salesforce.opportunity_contact_role
        {{ source('salesforce', 'opportunity_contact_role') }}

where not is_deleted and not _fivetran_deleted
)

select * from final
