-- stg_salesforce_deel__leads_backup

{{ config(
    materialized = 'table',
    schema = 'salesforce_deel',
    tags = ['monthly']
  )
}}

with final as (
    select
        -- IDs
        id as lead_id,
        converted_contact_id as contact_id,

        -- Strings
        mql_product_category_c as mql_product_category,
        mql_reason_c as mql_reason,
        lower(replace(mql_reason_details_c, '"', '')) as mql_reason_details,

        -- Timestamps
        sales_ready_lead_date_c as sales_ready_at,
        sales_ready_lead_date_c::date as sales_ready_date,

    from {{ source('salesforce', 'lead_20250619') }}
    where
        name not ilike '%test%'
        -- both first and last name shouldn't be 1 char at the same time
        and (len(first_name) > 1 or len(last_name) > 1)
        and coalesce(first_name, '') != coalesce(last_name, '')
        and not email ilike any ('%test%', '%deel%')
        and is_deleted = false
)

select * from final
