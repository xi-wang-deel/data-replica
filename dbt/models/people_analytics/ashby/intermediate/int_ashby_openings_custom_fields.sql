-- int_ashby_openings_custom_fields.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with flattened_custom_fields as ( -- Base for the Custom fields, already filtered on the Opening Version type, and where they are still valid
    select
        ov.opening_id,
        f.key as custom_field_id,
        f.value::string as custom_field_value
    from {{ ref('stg_ashby_deel__openings_version') }} as ov,
        lateral flatten(input => parse_json(ov.custom_fields)) as f
    where ov.is_latest_version

),

value_select_options as ( -- CTE to get the values for the Value Select and MultiValueSelect types in the Custom Fields table
    select
        cf.custom_field_id,
        cf.custom_field_title,
        cf.field_type,
        cf.configuration,
        v.value:value::string as option_value,
        v.value:label::string as option_label
    from {{ ref('stg_ashby_deel__custom_fields') }} as cf,
        lateral flatten(input => parse_json(cf.configuration):selectableValues) as v
    where
        (cf.field_type = 'ValueSelect' or cf.field_type = 'MultiValueSelect')
        and cf.object_type = 'opening_version'
        and cf.deactivated_at is null
),

formatted_custom_fields as ( -- Gets the direct value for the custom field or gets them using the ValueSelect options
    select
        fcf.opening_id,
        cf.custom_field_id,
        coalesce(cf.custom_field_title, vso.custom_field_title) as custom_field_title,
        case
            when cf.field_type = 'ValueSelect' then vso.option_label
            else fcf.custom_field_value
        end as custom_field_value
    from flattened_custom_fields as fcf
        left join {{ ref('stg_ashby_deel__custom_fields') }} as cf
            on fcf.custom_field_id = cf.custom_field_id
        left join value_select_options as vso
            on
                fcf.custom_field_id = vso.custom_field_id
                and fcf.custom_field_value = vso.option_value
),

expanded_table as ( -- CTE to expand the custom fields json and join it with the base table
    select
        o.opening_id,
        fcf.custom_field_id,
        fcf.custom_field_title,
        fcf.custom_field_value
    from {{ ref('stg_ashby_deel__openings') }} as o
        left join formatted_custom_fields as fcf
            on o.opening_id = fcf.opening_id
),

prm_pim_base as ( -- get all the entries for PRM/PIM and clean them
    select
        et.opening_id,
        et.custom_field_title,
        replace(replace(replace(c.value, '[', ''), ']', ''), '"', '') as cleaned_cf -- clean the custom field format

    from expanded_table as et,
        lateral split_to_table(et.custom_field_value, ',') as c
    where et.custom_field_title = 'PRM & PIM Country'
),

prm_pim_values as ( -- get the country names instead of the keys
    select
        b.opening_id,
        b.cleaned_cf as custom_field_value,
        b.custom_field_title,
        vso.option_label
    from prm_pim_base as b
        left join value_select_options as vso
            on custom_field_value = vso.option_value

),

prm_pim_agg as ( -- aggregate all the countries for the same opening ID
    select
        opening_id,
        custom_field_title,

        listagg(option_label, ', ') as custom_field_value
    from prm_pim_values
    group by all
),

final as ( -- Linking each custom field to it's own column
    select
        et.opening_id,
        max(case when trim(lower(et.custom_field_title)) = 'prm & pim job family' then et.custom_field_value end) as prm_pim_family,
        max(case when trim(lower(et.custom_field_title)) = 'change history + notes' then et.custom_field_value end) as change_history,
        max(case when trim(lower(et.custom_field_title)) = 'is backfill?' then et.custom_field_value end) as is_backfill,
        max(case when trim(lower(et.custom_field_title)) = 'target hire month' then et.custom_field_value end) as target_hire_month,
        max(case when trim(lower(et.custom_field_title)) = 'finance department' then et.custom_field_value end) as finance_department,
        max(case when trim(lower(et.custom_field_title)) = 'sales - product line' then et.custom_field_value end) as sales_product_line,
        max(case when trim(lower(et.custom_field_title)) = 'standardized job title' then et.custom_field_value end) as standardized_job_title,
        max(case when trim(lower(et.custom_field_title)) = 'head of department' then et.custom_field_value end) as department_head,
        max(case when trim(lower(et.custom_field_title)) = 'sales region' then et.custom_field_value end) as sales_region,
        max(case when trim(lower(et.custom_field_title)) = 'sales - sub region' then et.custom_field_value end) as sales_sub_region,
        max(case when trim(lower(et.custom_field_title)) = 'sales - segment' then et.custom_field_value end) as sales_segment,
        max(case when trim(lower(et.custom_field_title)) = 'headcount type' then et.custom_field_value end) as hc_type,
        max(case when trim(lower(et.custom_field_title)) = 'country tier' then et.custom_field_value end) as country_tier,
        max(case when trim(lower(et.custom_field_title)) = 'org' then et.custom_field_value end) as org,
        max(case when trim(lower(et.custom_field_title)) = 'director' then et.custom_field_value end) as director,
        max(case when trim(lower(et.custom_field_title)) = 'compensation range' then et.custom_field_value end) as compensation_range,
        max(case when trim(lower(et.custom_field_title)) = 'employment type' then et.custom_field_value end) as employment_type,
        max(case when trim(lower(et.custom_field_title)) = 'target start date' then et.custom_field_value end) as cf_target_start_date,
        max(case when trim(lower(et.custom_field_title)) = 'sales - sales lead' then et.custom_field_value end) as sales_lead,
        max(case when trim(lower(et.custom_field_title)) = 'target hire date' then et.custom_field_value end) as custom_field_target_hire_date,
        max(case when trim(lower(et.custom_field_title)) = 'sales job profile' then et.custom_field_value end) as sales_job_profile,
        max(case when trim(lower(et.custom_field_title)) = 'change date' then et.custom_field_value end) as change_date,
        max(case when trim(lower(et.custom_field_title)) = 'audit test' then et.custom_field_value end) as audit_test,
        max(case when trim(lower(et.custom_field_title)) = 'employment type (fte/ic)' then et.custom_field_value end) as employment_type_fte_ic,
        max(case when trim(lower(et.custom_field_title)) = 'priority' then et.custom_field_value end) as priority,
        max(case when trim(lower(et.custom_field_title)) = 'approved by' then et.custom_field_value end) as approved_by,
        max(case when trim(lower(p.custom_field_title)) = 'prm & pim country' then p.custom_field_value end) as prm_pim_country,
        max(case when trim(lower(et.custom_field_title)) = 'sub-team' then et.custom_field_value end) as sub_team,
        max(case when trim(lower(et.custom_field_title)) = 'job seniority level' then et.custom_field_value end) as job_seniority_level,
        max(case when trim(lower(et.custom_field_title)) = 'sales - sales team' then et.custom_field_value end) as sales_team,
        max(case when trim(lower(et.custom_field_title)) = 'hiring manager' then et.custom_field_value end) as cf_hiring_manager,
        max(case when trim(lower(et.custom_field_title)) = 'backfill team member name' then et.custom_field_value end) as backfill_name

    from expanded_table as et
        left join prm_pim_agg as p
            on et.opening_id = p.opening_id
    group by all
)

select * from final
