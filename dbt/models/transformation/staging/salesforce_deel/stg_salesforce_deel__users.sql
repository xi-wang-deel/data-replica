-- stg_salesforce_deel__users.sql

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
        segment_c as segment,
        team_c as team,
        sales_lead_c as sales_lead,
        manager_c as manager,
        role_c as role,
        seniority_level_c as seniority_level,
        products_c as products,

        -- Booleans
        is_manager_c as is_manager,

        -- Timestamps
        created_date as user_created_at,
        last_modified_date as user_last_modified_at

    from {{ source('salesforce','user') }}
)

select * from final
