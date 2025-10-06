-- int_ashby_offers.sql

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
        ov.offer_version_id,
        ov.offer_version_created_at,
        ov.offer_id,
        ov.opening_id,
        f.key as custom_field_id,
        f.value::string as custom_field_value
    from {{ ref('stg_ashby_deel__offers_version') }} as ov,
        lateral flatten(input => parse_json(ov.custom_fields)) as f

),

value_select_options as ( -- CTE to get the values for the Value Select types in the Custom Fields table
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
        cf.field_type = 'ValueSelect'
        and cf.object_type = 'offer_version'
        and cf.deactivated_at is null
),

formatted_custom_fields as ( -- Gets the direct value for the custom field or gets them using the ValueSelect options
    select
        fcf.offer_version_id,
        fcf.offer_version_created_at,
        fcf.offer_id,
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
        ov.offer_version_id,
        ov.offer_version_created_at,
        ov.offer_id,
        ov.opening_id,
        o.application_id,
        fcf.custom_field_id,
        fcf.custom_field_title,
        fcf.custom_field_value
    from {{ ref('stg_ashby_deel__offers_version') }} as ov
        left join formatted_custom_fields as fcf
            on
                ov.offer_id = fcf.offer_id
                and ov.offer_version_id = fcf.offer_version_id
        left join {{ ref('stg_ashby_deel__offers') }} as o
            on ov.offer_id = o.offer_id
),

base as ( -- Linking each custom field to it's own column
    select
        offer_version_id,
        offer_version_created_at,
        offer_id,
        application_id,
        opening_id,
        max(case when custom_field_title = 'Job Title' then custom_field_value end) as job_title,
        max(case when custom_field_title = 'Is this a Payspace hire?' then custom_field_value end) as is_payspace_hire,
        max(case when custom_field_title = 'Is this a Payspace internal movement?' then custom_field_value end) as is_payspace_internal_movement,
        max(case when custom_field_title = 'Equity (New Hire Grant in USD)' then custom_field_value end) as usd_equity,
        max(case when custom_field_title = 'Candidate Name' then custom_field_value end) as candidate_name,
        max(case when custom_field_title = 'Is this a PYG offer?' then custom_field_value end) as is_pyg_offer,
        max(case when custom_field_title = 'Worker ID #' then custom_field_value end) as worker_id,
        max(case when custom_field_title = 'Sales Product Line' then custom_field_value end) as sales_product_line,
        max(case when custom_field_title = 'Additional Notes' then custom_field_value end) as additional_notes,
        max(case when custom_field_title = 'Is a People Manager?' then custom_field_value end) as is_people_manager,
        max(case when custom_field_title = 'Sales Lead' then custom_field_value end) as sales_lead,
        max(case when custom_field_title = 'Acquired Company?' then custom_field_value end) as is_acquired_company,
        max(case when custom_field_title = 'Probation Period (# of days)' then custom_field_value end) as probation_period_days,
        max(case when custom_field_title = 'Employment Type' then custom_field_value end) as employment_type,
        max(case when custom_field_title = 'Is this a PayGroup Hire?' then custom_field_value end) as is_paygroup_hire,
        max(case when custom_field_title = 'Department' then custom_field_value end) as department,
        max(case when custom_field_title = 'Equity Shares' then custom_field_value end) as equity_shares,
        max(case when custom_field_title = 'Renewable Probation Period' then custom_field_value end) as renewable_probation_period,
        max(case when custom_field_title = 'Manager' then custom_field_value end) as manager,
        max(case when custom_field_title = 'Salary' then parse_json(custom_field_value):"currencyCode" end)::string as salary_currency,
        max(case when custom_field_title = 'Salary' then parse_json(custom_field_value):"value" end) as salary_value,
        max(case when custom_field_title = 'Split' then custom_field_value end) as split,
        max(case when custom_field_title = 'Sales - Sales Team' then custom_field_value end) as sales_team,
        max(case when custom_field_title = 'Approved Offer already extended' then custom_field_value end) as is_approved_offer_already_extended,
        max(case when custom_field_title = 'Hire remotely using Deel?' then custom_field_value end) as is_hire_remotely_using_deel,
        max(case when custom_field_title = 'Country of Residence' then custom_field_value end) as country_of_residence,
        max(case when custom_field_title = 'Candidate Personal Email Address' then custom_field_value end) as candidate_email,
        max(case when custom_field_title = 'Start Date' then custom_field_value end) as start_date,
        max(case when custom_field_title = 'Offer Expiration Date' then custom_field_value end) as offer_expiration_date,
        max(case when custom_field_title = 'Req No.' then custom_field_value end) as req_number,
        max(case when custom_field_title = 'OTE' then custom_field_value end) as ote,
        max(case when custom_field_title = 'Is this a Hofy offer?' then custom_field_value end) as is_hofy_offer,
        max(case when custom_field_title = 'Currency to be paid in' then custom_field_value end) as currency_to_be_paid_in,
        max(case when custom_field_title = 'Target Variable Compensation' then custom_field_value end) as target_variable_compensation,
        max(case when custom_field_title = 'Sales Segment' then custom_field_value end) as sales_segment

    from expanded_table
    group by all
),

final as (
    select
        b.offer_version_id,
        b.offer_version_created_at,
        b.offer_id,
        b.application_id,
        b.opening_id,
        b.worker_id,

        b.employment_type,
        b.department,
        b.manager,
        b.candidate_email,
        b.candidate_name,
        b.job_title,
        o.offer_acceptance_status,
        b.salary_currency,
        b.sales_product_line,
        b.sales_lead,
        b.additional_notes,
        b.sales_team,
        b.country_of_residence,
        b.currency_to_be_paid_in,
        b.sales_segment,

        b.usd_equity,
        b.salary_value,
        b.probation_period_days,
        b.equity_shares,
        b.renewable_probation_period,
        b.split,
        b.req_number,
        b.ote,
        b.target_variable_compensation,
        row_number() over (partition by b.offer_id order by b.offer_version_created_at asc) as offer_version,

        b.is_payspace_hire,
        b.is_payspace_internal_movement,
        b.is_pyg_offer,
        b.is_acquired_company,
        b.is_paygroup_hire,
        b.is_people_manager,
        b.is_approved_offer_already_extended,
        b.is_hire_remotely_using_deel,
        b.is_hofy_offer,

        coalesce(lead(b.start_date) over (partition by b.offer_id order by b.offer_version_created_at desc) != b.start_date, false)
            as was_start_date_modified,
        coalesce(lead(b.salary_value) over (partition by b.offer_id order by b.offer_version_created_at desc) != b.salary_value, false)
            as was_salary_value_modified,
        coalesce(lead(b.employment_type) over (partition by b.offer_id order by b.offer_version_created_at desc) != b.employment_type, false)
            as was_employment_type_modified,
        coalesce(lead(b.job_title) over (partition by b.offer_id order by b.offer_version_created_at desc) != b.job_title, false)
            as was_job_title_modified,
        max(b.offer_version_created_at) over (partition by b.offer_id) = b.offer_version_created_at as is_current_offer,
        max(b.offer_version_created_at) over (partition by b.application_id) = b.offer_version_created_at as is_last_application_offer,

        b.start_date,
        b.offer_expiration_date,
        o.offer_decided_at

    from base as b
        left join {{ ref('stg_ashby_deel__offers') }} as o
            on b.offer_id = o.offer_id
)

select * from final
