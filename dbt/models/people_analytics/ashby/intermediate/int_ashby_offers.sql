-- int_ashby_offers.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with cleaned_custom_fields as ( -- Base for the Custom fields, already filtered on the Offer Version type, and where they are still valid
    select
        custom_field_id,
        custom_field_title,
        field_type
    from {{ ref('stg_ashby_deel__custom_fields') }}
    where
        object_type = 'offer_version'
        and deactivated_at is null

),

expanded_table as ( -- CTE to expand the custom fields json and join it with the base table
    select
        ov.offer_version_id,
        ov.organization_id,
        o.application_id,
        ov.offer_version_created_at,
        ov.offer_id,
        ov.opening_id,
        cf.custom_field_id,
        cf.custom_field_title,
        cf.field_type,
        case
            when
                cf.field_type = 'Currency'
                then json_fields[cf.custom_field_id]:value::string || ' ' || json_fields[cf.custom_field_id]:currencyCode::string
            when cf.field_type in ('String', 'ValueSelect', 'Date', 'LongText') then json_fields[cf.custom_field_id]::string
            when cf.field_type = 'Boolean' then json_fields[cf.custom_field_id]::boolean::string
            when cf.field_type = 'Number' then json_fields[cf.custom_field_id]::number::string
            when cf.field_type = 'MultiValueSelect' then json_fields[cf.custom_field_id]::string
            else json_fields[cf.custom_field_id]::string
        end as field_value
    from {{ ref('stg_ashby_deel__offers_version') }} as ov
        left join {{ ref('stg_ashby_deel__offers') }} as o
            on ov.offer_id = o.offer_id
        cross join cleaned_custom_fields as cf,
        lateral (select parse_json(ov.custom_fields) as json_fields)

    where json_fields[cf.custom_field_id] is not null
),

base as ( -- Linking each custom field to it's own column
    select
        offer_version_id,
        offer_version_created_at,
        offer_id,
        application_id,
        opening_id,
        max(case when custom_field_title = 'Candidate Personal Email Address' then field_value end) as candidate_email,
        max(case when custom_field_title = 'Manager' then field_value end) as manager,
        max(case when custom_field_title = 'Candidate Name' then field_value end) as candidate_name,
        max(case when custom_field_title = 'Job Title' then field_value end) as job_title,
        max(case when custom_field_title = 'Country of Residence' then field_value end) as country,
        max(case when custom_field_title = 'OTE' then field_value end) as ote,
        max(case when custom_field_title = 'Salary' then field_value end) as salary,
        max(case when custom_field_title = 'Start Date' then field_value end) as start_date,
        max(case when custom_field_title = 'Offer Expiration Date' then field_value end) as offer_expiration_date,
        max(case when custom_field_title = 'Is a People Manager?' then field_value end) as is_people_manager,
        max(case when custom_field_title = 'Employment Type' then field_value end) as employment_type,
        max(case when custom_field_title = 'Department' then field_value end) as department,
        max(case when custom_field_title = 'worker id #' then field_value end) as worker_id,
        max(case when custom_field_title = 'Split' then field_value end) as split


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
        b.split,
        b.manager,
        b.candidate_email,
        b.candidate_name,
        b.job_title,
        b.country,
        o.offer_acceptance_status,
        split(b.ote, ' ')[1]::string as ote_currency,
        split(b.salary, ' ')[1]::string as salary_currency,

        split(b.ote, ' ')[0]::number as ote_value,
        split(b.salary, ' ')[0]::number as salary_value,
        row_number() over (partition by b.offer_id order by b.offer_version_created_at asc) as offer_version,

        coalesce(lead(b.start_date) over (partition by b.offer_id order by b.offer_version_created_at desc) != b.start_date, false)
            as was_start_date_modified,
        coalesce(lead(salary_value) over (partition by b.offer_id order by b.offer_version_created_at desc) != salary_value, false)
            as was_salary_value_modified,
        coalesce(lead(b.employment_type) over (partition by b.offer_id order by b.offer_version_created_at desc) != b.employment_type, false)
            as was_employment_type_modified,
        coalesce(lead(b.job_title) over (partition by b.offer_id order by b.offer_version_created_at desc) != b.job_title, false)
            as was_job_title_modified,
        max(b.offer_version_created_at) over (partition by b.offer_id) = b.offer_version_created_at as is_current_offer,

        b.start_date,
        b.offer_expiration_date,
        o.offer_decided_at

    from base as b
        left join {{ ref('stg_ashby_deel__offers') }} as o
            on b.offer_id = o.offer_id
)

select * from final
