-- stg_salesforce_deel__users

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as user_id,
        manager_id,

        -- Strings
        name,
        email,
        title,
        country,
        region_c as region,
        sub_region_c as sub_region,
        region_tier_c as region_tier,
        deel_department_c as deel_department,
        sub_department_c as sub_department,
        case
            when user_sales_segment_c = 'ALL' then 'SMB'
            when user_sales_segment_c in ('SMB', 'MM', 'ENT') then user_sales_segment_c
            else 'no_segment_attributed'
        end as segment,
        user_sales_segment_c as segment_detailed,
        -- TODO: Pipe in correct field for sub_segment, not yet implemented on Salesforce
        case when user_sales_segment_c in ('SMB', 'ALL') then 'SMB2' end as sub_segment,
        -- this case statement comes from Mario's mapping. We will have to re-do this after the salesforce-user-overhaul is finished ~ end Q2 '24.
        case
            when role_c in ('Account Executive (New Business)', 'Account Executive', 'Account Executive (Hybrid)') then 'AE'
            when role_c in ('Account Executive (Client Development)', 'Global Workforce Consultant') then 'GWC'
            when role_c in ('Sales Development Representative (Outbound)', 'Sales Development Representative (Inbound)') then 'SDR'
        end as sales_role,
        team_c as team,
        sales_lead_c as sales_lead,
        manager_c as manager,
        role_c as role,
        seniority_level_c as seniority_level,
        products_c as products,
        department,
        time_zone_sid_key as user_timezone,

        --Numerics
        datediff('hour', current_timestamp, convert_timezone('UTC', time_zone_sid_key, current_timestamp)) as hours_to_utc,

        -- Booleans
        is_manager_c as is_manager,
        is_active as is_currently_active,
        name like '%Integration%' as is_integration,

        -- Timestamps
        created_date as user_created_at,
        last_modified_date as user_last_modified_at
    from {{ source('salesforce', 'user') }}
)

select * from final
