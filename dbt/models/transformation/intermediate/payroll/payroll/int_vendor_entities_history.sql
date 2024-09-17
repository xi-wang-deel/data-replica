-- int_vendor_entities_history.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['home_id', 'vendor', 'created_at']) }} as unique_key,
        home_id as legal_entity_id,

        -- Strings
        vendor,

        -- Numerics
        /*
           Ranking vendor per entity to get the most recent record in fact and dim tables that does not take account historical values
        */
        row_number() over (partition by home_id order by created_at desc) as entity_vendor_order_desc,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at as vendor_entity_created_at,
        /*
           Lead code to identify the vendor "activated date" and "inactivation date" for each entity
        */
        coalesce(lead(created_at) over (partition by legal_entity_id order by created_at), '2100-01-01') as lead_vendor_integrated_at

    from {{ ref('stg_deel_payroll_processing_api__vendor_mapping_history') }}
    where
        /*
            Vendor_mapping_history table stored records related to different payroll objects
            The filter here is to select only the records related to legal entity object to track their payroll vendors
        */
        home_table = 'BACKEND_LEGAL_ENTITY'
        and vendor_entity = 'LEGAL_ENTITY'
)

select *
from final
