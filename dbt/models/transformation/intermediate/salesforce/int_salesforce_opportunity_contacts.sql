-- int_salesforce_opportunity_contacts

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['salesforce']
    )
}}

-- Contacts linked to an opportunity
with opportunity_contact_roles as (
    select distinct
        opportunity_id,
        contact_id
    from {{ ref('stg_salesforce_deel__opportunity_contact_roles') }}
),

-- Main Point of Contact linked to an opportunity
opportunity_main_poc as (
    select
        opportunity_id,
        opportunity_main_poc_contact_id as contact_id
    from {{ ref('stg_salesforce_deel__opportunities') }}
),

-- All contacts linked to an opportunity in case the main POC is not in the contact roles
all_contacts as (
    select * from opportunity_contact_roles
    
    union
    
    select * from opportunity_main_poc
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['opportunity_id', 'contact_id']) }} as unique_key,
        *
    from all_contacts
)

select * from final
