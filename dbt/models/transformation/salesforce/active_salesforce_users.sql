{{ config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

with salesforce_user as (
    select *
    from {{ source('salesforce', 'user') }}
),

gainsight_user as (
    select *
    from {{ ref('stg_gainsight_deel__user') }}
),

final as (
    select
    -- IDs
        u.id as user_id,
        u.manager_id as manager_id,
        u.user_role_id as user_role_id,
        gu.user_id as gs_user_id,

    -- Strings
        u.name as user_name,
        u.email as user_email,
        u.title as title,
        u.team_c as team,
        u.department as department,
        u.sub_department_c as sub_department,
        u.segment_c as segment,
        u.region_c as region,
        u.sub_region_c as sub_region,
        u.sales_lead_c as sales_lead,
        u.time_zone_sid_key as user_timezone,
        u.role_c as role,
        u.deel_department_c as deel_department,
        u.seniority_level_c as seniority_level,
        manager.name as manager_name,
        u.products_c as products,
        u.region_tier_c as region_tier,
        u.country,

    -- numerics

    -- booleans
        u.is_active,
        u.is_manager_c as is_manager,

    -- Dates
        u.created_date as created_date

    -- Timestamps

    -- Semi-structured data

    from
        salesforce_user as u
        left join salesforce_user as manager
            on manager.id = u.manager_id
        left join gainsight_user as gu
            on u.id = gu.sf_user_id
)

select *
from final
