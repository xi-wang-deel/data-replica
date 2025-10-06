-- stg_salesforce_deel__users

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

{% set sdr_related_roles = (
    'Sales Development Representative (Outbound)',
    'Manager, Sales Development Outbound',
    'Director, Sales Development',
    'Manager, Sales Development',
    'Team Lead, Sales Development',
    'HR Sales Development Rep',
    'Deel IT Sales Development Rep',
    'Mobility Sales Development Rep',
    'GWC Sales Development Representative'
 ) %}

{% set ae_related_roles = (
    'Account Executive (New Business)',
    'Account Executive (Hybrid)',
    'Account Executive (Strategic Accounts)',
    'GP Solutions Consultant',
    'PEO Solutions Consultant',
    'Account Executive',
    'Manager, Sales',
    'Director, Sales',
    'Head of Sales',
    'Engage Solutions Consultant',
    'Country Leader',
    'Deel IT Solutions Consultant',
    'Global Workforce Consultant'
) %}

{% set cs_role_patterns = {
    'head_of_cs': ['%head%'],
    'associate_cs_director': ['%associate%director%'],
    'cs_director': ['%director%'],
    'cs_lead': ['%lead%'],
    'cs_advocate': ['%advocate%'],
    'cs_consultant': ['%consultant%'],
    'senior_cs_manager': ['senior manager,%', 'senior manager%'],
    'cs_manager': ['manager,%', 'manager%'],
    'senior_csm': ['%senior%customer%success%manager%'],
    'associate_csm': ['%associate%customer%success%manager%', '%customer%success%associate%'],
    'csm': ['%customer%success%manager%']
} %}

with final as (
    select
        -- IDs
        id as user_id,
        manager_id,

        -- Strings
        name,
        email,
        username,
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
        -- Set sub-segment to SMB1/2 for SMB but ENT/MM for others
        case
            when left(sub_segment_c, 2) = 'MM' then 'MM'
            else coalesce(sub_segment_c, user_sales_segment_c)
        end as sub_segment,
        case
            when user_role_c = 'Account Executive' then 'AE'
            when role_c = 'GWC Sales Development Representative' then 'GWC SDR'
            when user_role_c in ('Global Workforce Consultant', 'Account Manager') then 'GWC'
            when user_role_c in ('SDR', 'Solutions Consultant') then user_role_c
        end as sales_role,
        case
            {% for role, patterns in cs_role_patterns.items() %}
                {% for pattern in patterns %}
                    when lower(title) like '{{ pattern }}' then '{{ role }}'
                {% endfor %}
            {% endfor %}
        end as cs_role,
        case
            when role_c in {{ sdr_related_roles }} then 'SDR'
            when role_c in {{ ae_related_roles }} then 'AE'
            when role_c = 'Partner Manager' then 'Partner Manager'
            else 'Other'
        end as role_group,
        sales_lead_c as sales_lead,
        manager_c as manager,
        role_c as role,
        seniority_level_c as seniority_level,
        products_c as products,
        case
            when products_c = 'Mobility' then 'mob'
            when products_c in ('Enterprise Global Payroll', 'Global Payroll') then 'gp'
            when products_c = 'Deel IT' then 'it'
            when products_c = 'HRIS' then 'hris'
            when products_c = 'PEO' then 'peo'
            when products_c = 'Local Payroll' then 'lp'
            else 'general'
        end as product_routing_category,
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
