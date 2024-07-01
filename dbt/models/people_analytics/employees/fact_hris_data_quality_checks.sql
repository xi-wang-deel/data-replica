-- fact_hris_data_quality_checks.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

/* The code below runs a query on the information schema table of
the spreadsheet and deel hris tables to get the timestamp when
they are altered for the last time.
This information will be used to generate the 'checked_at' column,
with the logic min of table build time and last refresh for spreadsheet ingest */

{%- if execute -%}
    {%- set ssot_query -%}
        SELECT
            last_altered
        from
            PEOPLE_ANALYTICS_RAW.INFORMATION_SCHEMA.TABLES
        WHERE
            TABLE_SCHEMA = 'GOOGLE_SHEETS'
            AND TABLE_NAME = 'HRIS_SSOT_SPREADSHEET'
    {% endset %}
    {%- set ssot_query_result = run_query(ssot_query) -%}
    {%- set last_altered_ssot = ssot_query_result.columns[0].values()[0] -%}

    {%- set hris_query -%}
        SELECT
            last_altered
        from
            PEOPLE_ANALYTICS.INFORMATION_SCHEMA.TABLES
        WHERE
            TABLE_SCHEMA = 'DBT_EMPLOYEES'
            AND TABLE_NAME = 'DIM_DEEL_EMPLOYEES_HRIS'
    {% endset %}
    {%- set hris_query_result = run_query(hris_query) -%}
    {%- set last_altered_hris = hris_query_result.columns[0].values()[0] -%}

{% else %}
    {%- set last_altered_ssot = null -%}
    {%- set last_altered_hris = null -%}
{% endif %}

with acquired_org_check as (
    with ssot as (
        select
            work_email,
            acquired_org
        from
            people_analytics_raw.google_sheets.hris_ssot_spreadsheet
        where
            work_email != '.@deel.com'
            and worker_number is not null
    )

    select
        hris.worker_id::varchar as hris_profile_id,
        hris.contract_oid,
        hris.preferred_name,
        hris.is_contract_active_now,
        hris.contract_type_main,
        'acquired_org_check' as data_check_name,
        ssot.acquired_org::varchar as ssot_value,
        hris.acquired_org::varchar as hris_value,
        hris.acquired_org,
        hris.start_date as hris_start_date,
        (ssot_value is null) as ssot_is_null,
        (hris_value is null) as hris_is_null,
        least('{{ last_altered_hris }}', '{{ last_altered_ssot }}')::timestamp as checked_at
    from 
        {{ ref('dim_deel_employees_hris') }} as hris
        left join ssot on trim(hris.work_email) = trim(ssot.work_email)
    where
        trim(ssot.acquired_org::varchar) != trim(hris.acquired_org::varchar)
),

address_line_1_2_check as (
    with ssot as (
        select
            work_email,
            address_line_1_2
        from
            people_analytics_raw.google_sheets.hris_ssot_spreadsheet
        where
            work_email != '.@deel.com'
            and worker_number is not null
    )

    select
        hris.worker_id::varchar as hris_profile_id,
        hris.contract_oid,
        hris.preferred_name,
        hris.is_contract_active_now,
        hris.contract_type_main,
        'address_line_1_2_check' as data_check_name,
        ssot.address_line_1_2::varchar as ssot_value,
        hris.street::varchar as hris_value,
        hris.acquired_org,
        hris.start_date as hris_start_date,
        (ssot_value is null) as ssot_is_null,
        (hris_value is null) as hris_is_null,
        least('{{ last_altered_hris }}', '{{ last_altered_ssot }}')::timestamp as checked_at
    from
        {{ ref('dim_deel_employees_hris') }} as hris
        left join ssot on trim(hris.work_email) = trim(ssot.work_email)
    where
        ssot.address_line_1_2::varchar != hris.street::varchar
        or (concat(ssot_value, hris_value) is null)
),

ats_req__check as (
    with ssot as (
        select
            work_email,
            ats_req_
        from
            people_analytics_raw.google_sheets.hris_ssot_spreadsheet
        where
            work_email != '.@deel.com'
            and worker_number is not null
    )

    select
        hris.worker_id::varchar as hris_profile_id,
        hris.contract_oid,
        hris.preferred_name,
        hris.is_contract_active_now,
        hris.contract_type_main,
        'ats_req__check' as data_check_name,
        ssot.ats_req_::varchar as ssot_value,
        hris.ats_req_number::varchar as hris_value,
        hris.acquired_org,
        hris.start_date as hris_start_date,
        (ssot_value is null) as ssot_is_null,
        (hris_value is null) as hris_is_null,
        least('{{ last_altered_hris }}', '{{ last_altered_ssot }}')::timestamp as checked_at
    from
        {{ ref('dim_deel_employees_hris') }} as hris
        left join ssot on trim(hris.work_email) = trim(ssot.work_email)
    where
        ssot.ats_req_::varchar != hris.ats_req_number::varchar
),

base_comp_check as (
    with ssot as (
        select
            work_email,
            base_comp
        from
            people_analytics_raw.google_sheets.hris_ssot_spreadsheet
        where
            work_email != '.@deel.com'
            and worker_number is not null
    )

    select
        hris.worker_id::varchar as hris_profile_id,
        hris.contract_oid,
        hris.preferred_name,
        hris.is_contract_active_now,
        hris.contract_type_main,
        'base_comp_check' as data_check_name,
        ssot.base_comp::varchar as ssot_value,
        hris.base_compensation::varchar as hris_value,
        hris.acquired_org,
        hris.start_date as hris_start_date,
        (ssot_value is null) as ssot_is_null,
        (hris_value is null) as hris_is_null,
        least('{{ last_altered_hris }}', '{{ last_altered_ssot }}')::timestamp as checked_at
    from
        {{ ref('dim_deel_employees_hris') }} as hris
        left join ssot on trim(hris.work_email) = trim(ssot.work_email)
    where
        abs((
            hris.base_compensation - coalesce(try_cast(ssot.base_comp as number), 0)
        )) >= 1 or (concat(ssot_value, hris_value) is null)
),

country_check as (
    with ssot as (
        select
            work_email,
            country as ssot_column
        from
            people_analytics_raw.google_sheets.hris_ssot_spreadsheet
        where
            work_email != '.@deel.com'
            and worker_number is not null
    )

    select
        hris.worker_id::varchar as hris_profile_id,
        hris.contract_oid,
        hris.preferred_name,
        hris.is_contract_active_now,
        hris.contract_type_main,
        'country_check' as data_check_name,
        ssot.ssot_column::varchar as ssot_value,
        hris.country::varchar as hris_value,
        hris.acquired_org,
        hris.start_date as hris_start_date,
        (ssot_value is null) as ssot_is_null,
        (hris_value is null) as hris_is_null,
        least('{{ last_altered_hris }}', '{{ last_altered_ssot }}')::timestamp as checked_at
    from
        {{ ref('dim_deel_employees_hris') }} as hris
        left join ssot on trim(hris.work_email) = trim(ssot.work_email)
    where
        trim(ssot.ssot_column::varchar) != trim(hris.country::varchar)
        or (concat(ssot_value, hris_value) is null)
),

country_code_check as (
    with ssot as (
        select
            work_email,
            country_code as ssot_column
        from
            people_analytics_raw.google_sheets.hris_ssot_spreadsheet
        where
            work_email != '.@deel.com'
            and worker_number is not null
    )

    select
        hris.worker_id::varchar as hris_profile_id,
        hris.contract_oid,
        hris.preferred_name,
        hris.is_contract_active_now,
        hris.contract_type_main,
        'country_code_check' as data_check_name,
        ssot.ssot_column::varchar as ssot_value,
        hris.contract_country::varchar as hris_value,
        hris.acquired_org,
        hris.start_date as hris_start_date,
        (ssot_value is null) as ssot_is_null,
        (hris_value is null) as hris_is_null,
        least('{{ last_altered_hris }}', '{{ last_altered_ssot }}')::timestamp as checked_at
    from
        {{ ref('dim_deel_employees_hris') }} as hris
        left join ssot on trim(hris.work_email) = trim(ssot.work_email)
    where
        trim(ssot.ssot_column::varchar) != trim(hris.contract_country::varchar)
        or (concat(ssot_value, hris_value) is null)
),

currency_code_check as (
    with ssot as (
        select
            work_email,
            currency_code as ssot_column
        from
            people_analytics_raw.google_sheets.hris_ssot_spreadsheet
        where
            work_email != '.@deel.com'
            and worker_number is not null
    )

    select
        hris.worker_id::varchar as hris_profile_id,
        hris.contract_oid,
        hris.preferred_name,
        hris.is_contract_active_now,
        hris.contract_type_main,
        'currency_code_check' as data_check_name,
        ssot.ssot_column::varchar as ssot_value,
        hris.currency::varchar as hris_value,
        hris.acquired_org,
        hris.start_date as hris_start_date,
        (ssot_value is null) as ssot_is_null,
        (hris_value is null) as hris_is_null,
        least('{{ last_altered_hris }}', '{{ last_altered_ssot }}')::timestamp as checked_at
    from
        {{ ref('dim_deel_employees_hris') }} as hris
        left join ssot on trim(hris.work_email) = trim(ssot.work_email)
    where
        trim(ssot.ssot_column::varchar) != trim(hris.currency::varchar)
        or (concat(ssot_value, hris_value) is null)
),

title_check as (
    with ssot as (
        select
            work_email,
            title as ssot_column
        from
            people_analytics_raw.google_sheets.hris_ssot_spreadsheet
        where
            work_email != '.@deel.com'
            and worker_number is not null
    )

    select
        hris.worker_id::varchar as hris_profile_id,
        hris.contract_oid,
        hris.preferred_name,
        hris.is_contract_active_now,
        hris.contract_type_main,
        'title_check' as data_check_name,
        ssot.ssot_column::varchar as ssot_value,
        hris.job_title::varchar as hris_value,
        hris.acquired_org,
        hris.start_date as hris_start_date,
        (ssot_value is null) as ssot_is_null,
        (hris_value is null) as hris_is_null,
        least('{{ last_altered_hris }}', '{{ last_altered_ssot }}')::timestamp as checked_at
    from
        {{ ref('dim_deel_employees_hris') }} as hris
        left join ssot on trim(hris.work_email) = trim(ssot.work_email)
    where
        trim(ssot.ssot_column::varchar) != trim(hris.job_title::varchar)
        or (concat(ssot_value, hris_value) is null)
),

date_of_birth_check as (
    with ssot as (
        select
            work_email,
            date_of_birth as ssot_column
        from
            people_analytics_raw.google_sheets.hris_ssot_spreadsheet
        where
            work_email != '.@deel.com'
            and worker_number is not null
    )

    select
        hris.worker_id::varchar as hris_profile_id,
        hris.contract_oid,
        hris.preferred_name,
        hris.is_contract_active_now,
        hris.contract_type_main,
        'date_of_birth_check' as data_check_name,
        ssot.ssot_column::varchar as ssot_value,
        hris.date_of_birth::varchar as hris_value,
        hris.acquired_org,
        hris.start_date as hris_start_date,
        (ssot_value is null) as ssot_is_null,
        (hris_value is null) as hris_is_null,
        least('{{ last_altered_hris }}', '{{ last_altered_ssot }}')::timestamp as checked_at
    from
        {{ ref('dim_deel_employees_hris') }} as hris
        left join ssot on trim(hris.work_email) = trim(ssot.work_email)
    where
        to_varchar(to_date(ssot_value, 'MM/DD/YYYY'), 'YYYY-MM-DD') != trim(hris.date_of_birth::varchar)
        or (concat(ssot_value, hris_value) is null)
),

start_date_check as (
    with ssot as (
        select
            work_email,
            min(start_date::date) as start_date_ssot
        -- controling for rehires. Taking first hire start date for each email,
        from
            people_analytics_raw.google_sheets.hris_ssot_spreadsheet
        where
            work_email != '.@deel.com'
            and worker_number is not null
        group by
            1
    )

    select
        hris.worker_id::varchar as hris_profile_id,
        hris.contract_oid,
        hris.preferred_name,
        hris.is_contract_active_now,
        hris.contract_type_main,
        'start_date_check' as data_check_name,
        ssot.start_date_ssot::varchar as ssot_value,
        hris.start_date::varchar as hris_value,
        hris.acquired_org,
        hris.start_date as hris_start_date,
        (ssot_value is null) as ssot_is_null,
        (hris_value is null) as hris_is_null,
        least('{{ last_altered_hris }}', '{{ last_altered_ssot }}')::timestamp as checked_at
    from
        {{ ref('dim_deel_employees_hris') }} as hris
        left join ssot on trim(hris.work_email) = trim(ssot.work_email)
    where
        ssot_value != hris_value
        or (concat(ssot_value, hris_value) is null)
),

union_checks as (
    select *
    from
        acquired_org_check
    union all
    select *
    from
        address_line_1_2_check
    union all
    select *
    from
        ats_req__check
    union all
    select *
    from
        base_comp_check
    union all
    select *
    from
        country_check
    union all
    select *
    from
        country_code_check
    union all
    select *
    from
        currency_code_check
    union all
    select *
    from
        title_check
    union all
    select *
    from
        date_of_birth_check
    union all
    select *
    from
        start_date_check
)

,

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['hris_profile_id','contract_oid','data_check_name'] ) }} as unique_key,
        *
    from union_checks
    where
        hris_profile_id not in (
            select worker_number
            from
                people_analytics_raw.google_sheets.hris_ssot_spreadsheet
            where
                worker_number is not null
                and worker_number != 'ANS'
            group by
                1
            having
                count(*) > 1
        )
)

select * from final
