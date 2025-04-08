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
    where et.custom_field_title = 'PRM / PIM Country'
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
        max(case when et.custom_field_title = 'PRM and PIM Job Family' then et.custom_field_value end) as prm_pim_family,
        max(case when et.custom_field_title = 'Change History + Notes' then et.custom_field_value end) as change_history,
        max(case when et.custom_field_title = 'Is Backfill?' then et.custom_field_value end) as is_backfill,
        max(case when et.custom_field_title = 'Target Hire Month' then et.custom_field_value end) as target_hire_month,
        max(case when et.custom_field_title = 'Finance Department' then et.custom_field_value end) as finance_department,
        max(case when et.custom_field_title = 'Sales - Product Line' then et.custom_field_value end) as sales_product_line,
        max(case when et.custom_field_title = 'Standardized Job Title' then et.custom_field_value end) as standardized_job_title,
        max(case when et.custom_field_title = 'Head of Department' then et.custom_field_value end) as department_head,
        max(case when et.custom_field_title = 'Sales Region' then et.custom_field_value end) as sales_region,
        max(case when et.custom_field_title = 'Sales - Sub Region' then et.custom_field_value end) as sales_sub_region,
        max(case when et.custom_field_title = 'Sales - Segment' then et.custom_field_value end) as sales_segment,
        max(case when trim(et.custom_field_title) = 'HC Type' then et.custom_field_value end) as hc_type,
        max(case when trim(et.custom_field_title) = 'Country Tier' then et.custom_field_value end) as country_tier,
        max(case when trim(et.custom_field_title) = 'Org' then et.custom_field_value end) as org,
        max(case when trim(et.custom_field_title) = 'Director' then et.custom_field_value end) as director,
        max(case when trim(et.custom_field_title) = 'Compensation Range' then et.custom_field_value end) as compensation_range,
        max(case when trim(et.custom_field_title) = 'Employment Type' then et.custom_field_value end) as employment_type,
        max(case when trim(et.custom_field_title) = 'Target Start Date' then et.custom_field_value end) as cf_target_start_date,
        max(case when trim(et.custom_field_title) = 'Sales - Sales Lead' then et.custom_field_value end) as sales_lead,
        max(case when trim(et.custom_field_title) = 'Entity' then et.custom_field_value end) as entity,
        max(case when trim(et.custom_field_title) = 'Target Hire Date' then et.custom_field_value end) as custom_field_target_hire_date,
        max(case when trim(et.custom_field_title) = 'Deel Job Profile' then et.custom_field_value end) as deel_job_profile,
        max(case when trim(et.custom_field_title) = 'Sales Job Profile' then et.custom_field_value end) as sales_job_profile,
        max(case when trim(et.custom_field_title) = 'Change Date' then et.custom_field_value end) as change_date,
        max(case when trim(et.custom_field_title) = 'Audit Test' then et.custom_field_value end) as audit_test,
        max(case when trim(et.custom_field_title) = 'Employment Type (FTE/IC)' then et.custom_field_value end) as employment_type_fte_ic,
        max(case when trim(et.custom_field_title) = 'Priority' then et.custom_field_value end) as priority,
        max(case when trim(et.custom_field_title) = 'Approved by' then et.custom_field_value end) as approved_by,
        max(case when trim(p.custom_field_title) = 'PRM / PIM Country' then p.custom_field_value end) as prm_pim_country,
        max(case when trim(et.custom_field_title) = 'Sub-team' then et.custom_field_value end) as sub_team,
        max(case when trim(et.custom_field_title) = 'Job Seniority Level' then et.custom_field_value end) as job_seniority_level,
        max(case when trim(et.custom_field_title) = 'Sales - Sales Team' then et.custom_field_value end) as sales_team,
        max(case when trim(et.custom_field_title) = 'Hiring Manager' then et.custom_field_value end) as cf_hiring_manager,
        max(case when et.custom_field_title = 'Backfill team member name' then et.custom_field_value end) as backfill_name

    from expanded_table as et
        left join prm_pim_agg as p
            on et.opening_id = p.opening_id
    group by all
)

select * from final
