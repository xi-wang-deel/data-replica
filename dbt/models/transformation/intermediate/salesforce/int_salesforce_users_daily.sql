-- int_salesforce_users_daily.sql

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['daily']
) }}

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
    'Legal Pad Solutions Consultant',
    'Country Leader',
    'Deel IT Solutions Consultant',
    'Global Workforce Consultant',
    'PaySpace Solutions Consultant',
    'Mobility Solutions Consultant'
) %}

{% set cs_related_roles = (
    'Customer Success Manager',
    'Team Lead, Customer Success Manager',
    'Manager, CS',
    'Director, CS',
    'Head of CS'
    )
%}

{% set partner_related_roles = (
    'Partner Manager',
    'Partnership Manager',
    'Manager, Partnerships',
    'Director, Partnerships',
    )
%}

{% set solution_consultant_roles = (
    'Account Executive (New Business)',
    'Account Executive (Hybrid)',
    'Account Executive (Strategic Accounts)',
    'GP Solutions Consultant',
    'PEO Solutions Consultant',
    'Account Executive',
    'Manager, Sales',
    'Director, Sales',
    'Head of Sales',
    'Country Leader'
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

with users as (
    select * from {{ ref('stg_salesforce_deel__users_daily') }}
),

historical_regions as (
    select * from {{ ref('historical_region_sub_region_mapping') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['u.id', 'u.partition_date']) }} as user_date_id,
        u.id as user_id,
        u.manager_id,

        -- Strings
        u.name,
        u.email,
        u.title,
        u.country,
        coalesce(hr.current_region, u.region_c) as region,
        coalesce(hr.current_sub_region, u.sub_region_c) as sub_region,
        u.region_tier_c as region_tier,
        u.deel_department_c as deel_department,
        u.sub_department_c as sub_department,
        coalesce(u.user_sales_segment_c, u.segment_c) as segment_detailed,
        case
            when segment_detailed = 'ALL' then 'SMB'
            when segment_detailed in ('SMB', 'MM', 'ENT') then segment_detailed
            else 'no_segment_attributed'
        end as segment,
        case
            when left(u.sub_segment_c, 2) = 'MM' then 'MM'
            else coalesce(u.sub_segment_c, u.user_sales_segment_c)
        end as sub_segment,
        -- this case statement comes from Mario's mapping. We will have to re-do this after the salesforce-user-overhaul is finished ~ end Q2 '24.
        case
            when u.user_role_c = 'Account Executive' then 'AE'
            when u.role_c = 'GWC Sales Development Representative' then 'GWC SDR'
            when u.user_role_c in ('Global Workforce Consultant', 'Account Manager') then 'GWC'
            when u.user_role_c in ('SDR', 'Solutions Consultant') then u.user_role_c
        end as sales_role,
        case
            {% for role, patterns in cs_role_patterns.items() %}
                {% for pattern in patterns %}
                    when lower(u.title) like '{{ pattern }}' then '{{ role }}'
                {% endfor %}
            {% endfor %}
            else 'other'
        end as cs_role,
        case
            when u.role_c in {{ sdr_related_roles }} then 'SDR'
            when u.role_c in {{ ae_related_roles }} then 'AE'
            when u.role_c in {{ cs_related_roles }} or u.name = 'Gainsight Integration' then 'CS'
            when u.role_c in {{ partner_related_roles }} then 'Partner'
            when u.role_c = 'Sales Ops' then 'Sales Ops'
        end as role_group, -- used for QSC
        case
            when u.role_c in {{ solution_consultant_roles }} then 'AE'
            when u.role_c = 'Global Workforce Consultant' then 'GWC'
        end as solution_consultant_role, -- used for SC Referral Source
        case
            when u.role_c = 'Global Workforce Consultant' then 'Expansion'
            when u.role_c = 'Account Executive' and segment = 'ENT' then 'Both'
            when u.role_c = 'Account Executive' then 'New Business'
            when (
                u.role_c in ('Head of Sales', 'Account Executive (Hybrid)', 'Country Leader')
                or u.role_c like any ('Team Lead, %', 'Manager, %', 'Director, %')
            )
                then 'Both' -- this needed as there are roles that should not be credited at all e.g. Sales Engineer
        end as crediting_role, -- used for sales comp
        u.sales_lead_c as sales_lead,
        u.manager_c as manager,
        u.role_c as role,
        u.seniority_level_c as seniority_level,
        u.products_c as products,
        case
            when u.products_c = 'Mobility' then 'mob'
            when u.products_c in ('Enterprise Global Payroll', 'Global Payroll') then 'gp'
            when u.products_c = 'Deel IT' then 'it'
            when u.products_c = 'HRIS' then 'hris'
            when u.products_c = 'PEO' then 'peo'
            when u.products_c = 'Local Payroll' then 'lp'
            else 'general'
        end as product_routing_category,
        u.department,
        u.time_zone_sid_key as user_timezone,

        -- Numerics
        datediff('hour', current_timestamp, convert_timezone('UTC', u.time_zone_sid_key, current_timestamp)) as hours_to_utc,

        -- Booleans
        u.is_manager_c as is_manager,
        u.is_active,
        last_value(u.is_active) over (partition by u.id order by u.partition_date) as is_currently_active,

        -- Dates
        u.partition_date,
        max(u.partition_date) over () as max_partition_date,


        -- Timestamps
        u.created_date as user_created_at,
        u.last_modified_date as user_last_modified_at
    from
        users as u
        left join historical_regions as hr
            on
                u.region_c = hr.old_region
                and u.sub_region_c = hr.old_sub_region

)

select * from final
