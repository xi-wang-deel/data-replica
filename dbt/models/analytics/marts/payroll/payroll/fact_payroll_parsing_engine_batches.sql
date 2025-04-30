-- fact_payroll_parsing_engine_batches.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with batches as (
    select
        batch_id,
        organization_id,
        entity_id,
        template_id,
        batch_name,
        description,
        country,
        status,
        created_by_user_id,
        created_at,
        updated_at,
        count(distinct value:id::string) as count_parsed_ids
    from {{ ref('stg_deel_public__ytd_batches') }} as bat,
        lateral flatten(input => bat.final_data)
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['templ.template_id', 'bat.batch_id']) }} as unique_key,
        templ.template_id,
        bat.batch_id,
        bat.organization_id,
        bat.entity_id as legal_entity_id,


        -- Strings
        bat.batch_name,
        bat.description,
        bat.country,
        bat.status,
        templ.template_name,
        templ.template_description,
        u.email as creator_email,
        oc.name as creator_name,
        oc.manager_deel_work_email as creator_manager_deel_work_email,
        oc.manager_name as creator_manager_name,
        u2.email as template_creator_email,
        oc2.name as template_creator_name,
        oc2.manager_deel_work_email as template_creator_manager_deel_work_email,
        oc2.manager_name as template_creator_manager_name,
        org.name as organization_name,
        le.legal_entity_name,
        c.deel_region,
        c.sub_region,


        -- Numerics
        bat.created_by_user_id,
        templ.template_created_by_user_id,
        bat.count_parsed_ids,
        -- Booleans


        -- Dates
        bat.created_at,
        bat.updated_at,
        templ.template_created_at,
        templ.template_updated_at


    from {{ ref('stg_deel_public__ytd_templates') }} as templ
        left join batches as bat
            on templ.template_id = bat.template_id
        left join {{ ref('dim_user') }} as u
            on bat.created_by_user_id = u.user_id
        left join {{ ref('dim_user') }} as u2
            on templ.template_created_by_user_id = u2.user_id
        left join {{ ref('dim_organization') }} as org
            on bat.organization_id = org.organization_id
        left join {{ ref('dim_legal_entity') }} as le
            on bat.entity_id = le.legal_entity_id
        left join {{ ref('dim_deel_org_chart_relationships')}} oc
            on oc.deel_work_email = u.email
        left join {{ ref('dim_deel_org_chart_relationships')}} oc2
            on oc2.deel_work_email = u2.email
        left join {{ ref('dim_country')}} c
            on c.alpha_2 = bat.country
    )

select *
from final
