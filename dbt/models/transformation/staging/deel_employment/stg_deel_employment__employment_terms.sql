-- stg_deel_employment__employment_terms.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as employment_terms_id,
        employment_id,
        work_location_id,

        -- strings
        status,
        overtime_status,
        product_area,
        location,
        case --matching the nomenclature from public.hris_employments database
            when scale = 'WEEK' then 'weekly'
            when scale = 'MONTH' then 'monthly'
            when scale = 'TWO_WEEK' then 'biweekly'
            when scale = 'BI_MONTHLY' then 'semimonthly'
            when scale = 'HOUR' then 'hourly'
            when scale = 'DAY' then 'daily'
            when scale = 'YEAR' then 'annual'
        end as scale,
        type,
        change_type,
        pay_currency,
        division,
        change_reason,
        scope,
        pay_type,
        department,
        job_title,
        first_payroll_reference,
        last_payroll_reference,
        comments,
        -- removed from source
        null::varchar as pay_schedule,

        -- numerics
        rate,
        overtime_rate,
        try_to_number(full_time_percentage::varchar) as full_time_percentage,
        estimated_employer_cost,

        -- booleans


        -- dates
        desired_start_date,
        start_date,
        end_date,
        effective_date,

        -- timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(amended_items) as amended_items

    from {{ source('deel_employment_stream', 'employment_terms') }}
    where "_meta/op" != 'd'
)

select *
from final
