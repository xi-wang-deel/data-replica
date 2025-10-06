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
        lower(utm_campaign_c) as utm_campaign,
        coalesce(utm_medium_c, utm_source_c, utm_campaign_c, utm_content_c, utm_term_c, utm_place_c) is null as has_null_utm_params,
        case
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'Self-Sign-Up' and has_null_utm_params = true
                then 'self-signup'
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'In-App' and has_null_utm_params = true
                then 'in-app'
            when lead_source_category_v_2_c = 'Inbound-Marketing' and lead_source_v_2_c = 'Organic' and has_null_utm_params = true
                then 'organic'
            when lead_source_category_v_2_c = 'Inbound-Marketing' and lead_source_v_2_c is null
                then 'direct'
            else lower(utm_medium_c)
        end as utm_medium,
        case
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'Self-Sign-Up' and has_null_utm_params = true
                then 'self-signup'
            when lead_source_category_v_2_c = 'Inbound-Product' and lead_source_v_2_c = 'In-App' and has_null_utm_params = true
                then 'in-app'
            when lead_source_category_v_2_c = 'Inbound-Marketing' and lead_source_v_2_c = 'Organic' and has_null_utm_params = true
                then 'organic'
            when lead_source_category_v_2_c = 'Inbound-Marketing' and has_null_utm_params = true
                then 'direct'
            else lower(utm_source_c)
        end as utm_source,
        lower(utm_content_c) as utm_content,
        lower(utm_term_c) as utm_term,
        lower(utm_place_c) as utm_place,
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
