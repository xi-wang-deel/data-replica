-- dim_hris_quality_model.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

{%- set cut_off_date = '2024-01-01' %}
{%- set non_nullable_columns =
    [
        "annual_benefits_plan_cost",
        "annual_worker_cost_usd_estimated",
        "base_annual_compensation",
        "base_pay_currency",
        "base_pay_rate",
        "base_pay_scale",
        "business_control",
        "city",
        "contract_country",
        "contract_deel_region",
        "contract_deel_sub_region",
        "contract_id",
        "contract_start_date",
        "contract_status",
        "contract_type",
        "contract_type_main",
        "country_tier",
        "date_of_birth",
        "deel_people_id",
        "department",
        "department_head",
        "department_route",
        "department_top_level",
        "detailed_status",
        "estimated_usd_base_annual_compensation",
        "finance_department",
        "flc_multiplier",
        "full_address",
        "hr_business_partner",
        "hris_employment_id",
        "is_correct_finance_department",
        "job_profile",
        "job_title",
        "legal_entity_name",
        "legal_first_name",
        "legal_last_name",
        "manager_worker_id",
        "monthly_worker_cost_usd_estimated",
        "nationality",
        "ote_usd",
        "personal_email",
        "phone_number",
        "preferred_name",
        "region",
        "region_tier",
        "residence_country",
        "residence_deel_region",
        "residence_deel_sub_region",
        "state_province",
        "street",
        "tenure_days",
        "timezone",
        "work_email",
        "worker_id",
        "worker_start_date",
        "worker_status",
        "zip_code"
    ]
    %}

-- Add the tuples as Field Name, what to check, and allowed values
{%- set values_check = 
    [
        ("acquired_org", "acquired_org", "('Assemble', 'Atlantic Money', 'Capbase', 'Employ Africa Group', 'Hofy', 'Legalpad', 'Paygroup', 'Payspace', 'Roots', 'Safeguard Pay', 'Zavvy', 'Zeitgold')"),
        ("department_top_level", "department_top_level", "('COGS', 'G&A', 'S&M', 'Payspace', 'R&D', 'Hofy', 'Local Payroll')" ),
        ("work_email_domain", "split_part(work_email, '@',2)", "('letsdeel.com', 'deel.com', 'payspace.com')"),
        ("contract_region", "contract_deel_region", "('APAC', 'EMEA', 'LATAM', 'NAM')"),
        ("residence_region", "residence_deel_region", "('APAC', 'EMEA', 'LATAM', 'NAM')"),
    ]
%}

{%- set termination_fields = 
    [
        "termination_end_date",
        "termination_impact",
        "termination_type",
        "termination_reason"
    ]
%}

{%- set sales_fields = 
    [
        "sales_product_line",
        "sales_region",
        "sales_subregion",
        "sales_segment"
    ]
%}

-- Add here the name of the CTEs of the standalone checks
{%- set standalone_checks = 
    [
        "wrong_value_finance_department",
        "is_manager_diff_tier_2",
        "is_outside_age_threshold",
        "wrong_bonus_currency",
        "wrong_commission_currency",
        "has_different_countries",
        "has_conflicting_status",
        "ic_as_manager",
        "no_reports_manager",
        "currency_mismatch",
        "tier_mismatch",
        "email_special_characters"
    ]
%}

-- with inactive_workers as (
--     select worker_id
--     from {{ ref('dim_deel_employees_hris_cleaned') }}
--     where
--         detailed_status = 'inactive'
--         and worker_start_date >= '{{ cut_off_date }}'
-- ),

with last_payment_currency as (
    select
        hc.contract_id,
        t.currency
    from {{ ref('stg_deel_public__transactions') }} as t
        inner join {{ ref('stg_deel_public__contract') }} as c
            on t.contract_id = c.contract_id
        inner join {{ ref('dim_deel_employees_hris_cleaned') }} as hc
            on c.contract_oid = hc.contract_id
    where t.transaction_type = 'pay_in'
    qualify row_number() over (partition by t.contract_id order by t.created_at desc) = 1
),

manager_worker_data as (
    select
        hc.worker_id,
        hc.preferred_name,
        hc.acquired_org,
        hc.group_name,
        hc.department,
        hc.department_top_level,
        hc.worker_start_date,
        hc.worker_status,
        hc.department_tier_2 as worker_department,
        m_hc.department_tier_2 as manager_department,
        hc.department_route as worker_route,
        m_hc.department_route as manager_route,
        regexp_count(hc.department_route, '/') as worker_tier_count,
        regexp_count(m_hc.department_route, '/') as manager_tier_count,
        hc.department_tier_2 = m_hc.department_tier_2 as is_equal_dept_tier_2
    from {{ ref('dim_deel_employees_hris_cleaned') }} as hc
        left join {{ ref('dim_deel_employees_hris_cleaned') }} as m_hc
            on hc.manager_worker_id = m_hc.worker_id
    where hc.worker_start_date >= '{{ cut_off_date }}'
),

{% for field in non_nullable_columns %}
    is_missing_{{ field }} as (
        select
            worker_id,
            preferred_name,
            department,
            department_top_level,
            worker_start_date,
            worker_status,
            acquired_org,
            group_name,
            'Missing {{ field }}' as error_type,
            'The field {{ field }} does not have a value set' as error_description,
            null::text as failing_value,
            'N/A' as expected_value
        from {{ ref('dim_deel_employees_hris_cleaned') }}
        where
            {{ field }} is null and worker_start_date >= '{{ cut_off_date }}'
        {% if  field == 'slack_user_id' %} and detailed_status != 'inactive' and not (is_future_contract) {% endif %} -- exclude the check for inactive workers, as they might not have a slack user ID, as well future workers
    ),
{% endfor %}

{%- for field in termination_fields %}
    is_missing_{{ field }} as (
        select
            worker_id,
            preferred_name,
            department,
            department_top_level,
            worker_start_date,
            worker_status,
            acquired_org,
            group_name,
            'Field {{ field }} is null' as error_type,
            'The worker was terminated and the field {{ field }} does not have a value set' as error_description,
            null::text as failing_value,
            'N/A' as expected_value
        from {{ ref('dim_deel_employees_hris_cleaned') }}
        where {{ field }} is null and detailed_status = 'inactive' and worker_start_date >= '{{ cut_off_date }}'
    ),
{% endfor %}

{%- for field in sales_fields %}
    is_missing_{{ field }} as (
        select
            worker_id,
            preferred_name,
            department,
            department_top_level,
            worker_start_date,
            worker_status,
            acquired_org,
            group_name,
            'Field {{ field }} is null' as error_type,
            'The worker is in some  S&M Finance Department and the field {{ field }} does not have a value set' as error_description,
            null::text as failing_value,
            'N/A' as expected_value
        from {{ ref('dim_deel_employees_hris_cleaned') }}
        where {{ field }} is null and finance_department ilike '%S&M%' and worker_start_date >= '{{ cut_off_date }}'
    ),
{% endfor %}

-- excluding termination end date from the check, as someone can be active but have a future termination end date
{%- for field in termination_fields %}
    {% if field != "termination_end_date" %}
        {{ field }}_falsely_set as (
            select
                worker_id,
                preferred_name,
                department,
                department_top_level,
                worker_start_date,
                worker_status,
                acquired_org,
                group_name,
                'Field {{ field }} is falsely set' as error_type,
                'The worker was not terminated and the field {{ field }} has a value set' as error_description,
                {{ field }}::text as failing_value,
                'null' as expected_value
            from {{ ref('dim_deel_employees_hris_cleaned') }}
            where {{ field }} is not null and worker_status != 'terminated' and worker_start_date >= '{{ cut_off_date }}'
        ),
    {% endif %}
{% endfor %}

{%- for field_name, checked_column, check_condition in values_check %}
    wrong_value_{{ field_name }} as (
        select
            worker_id,
            preferred_name,
            department,
            department_top_level,
            worker_start_date,
            worker_status,
            acquired_org,
            group_name,
            'Wrong {{ field_name }} value' as error_type,
            'The value of the field {{ field_name }} is not in the allowed list' as error_description,
            {{ checked_column }}::text as failing_value,
            {%- set allowed_values = check_condition.replace("'","") %}
            'Allowed values: {{ allowed_values }}' as expected_value
        from {{ ref('dim_deel_employees_hris_cleaned') }}
        where {{ checked_column }} not in {{ check_condition }} and worker_start_date >= '{{ cut_off_date }}'
    ),
{% endfor %}

wrong_value_finance_department as (
    select
        worker_id,
        preferred_name,
        department,
        department_top_level,
        worker_start_date,
        worker_status,
        acquired_org,
        group_name,
        'Wrong Finance Department' as error_type,
        'The Finance Department value differs from the Deel Org Hierarchy Structure' as error_description,
        finance_department::text as failing_value,
        sot_finance_department as expected_value
    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where not (is_correct_finance_department) and finance_department is not null and worker_start_date >= '{{ cut_off_date }}'
),

-- is_manager_inactive as (
--     select
--         hc.worker_id,
--         hc.preferred_name,
--         hc.department,
--         hc.department_top_level,
--         hc.worker_start_date,
--         hc.worker_status,
--         hc.acquired_org,
--         hc.group_name,
--         'Manager is inactive' as error_type,
--         'The assigned manager is inactive' as error_description,
--         hc.manager_preferred_name::text as failing_value,
--         'N/A' as expected_value
--     from {{ ref('dim_deel_employees_hris_cleaned') }} as hc
--         left join inactive_workers as iw
--             on hc.manager_worker_id = iw.worker_id
--     where
--         iw.worker_id is not null
--         and hc.worker_status = 'active'
--         and worker_start_date >= '{{ cut_off_date }}'
-- ),

is_manager_diff_tier_2 as (
    select
        hc.worker_id,
        hc.preferred_name,
        hc.department,
        hc.department_top_level,
        hc.worker_start_date,
        hc.worker_status,
        hc.acquired_org,
        hc.group_name,
        'Department Tier 2 Mismatch' as error_type,
        'The Departments Tier 2 of the worker and their manager do not match. 
        It is expected that the worker has the same Department Tier 2 as their manager'
            as error_description,
        d.worker_department::text as failing_value,
        d.manager_department as expected_value

    from {{ ref('dim_deel_employees_hris_cleaned') }} as hc
        left join manager_worker_data as d
            on hc.worker_id = d.worker_id
    where not (d.is_equal_dept_tier_2)

),

is_outside_age_threshold as (
    select
        worker_id,
        preferred_name,
        department,
        department_top_level,
        worker_start_date,
        worker_status,
        acquired_org,
        group_name,
        'Age outside threshold' as error_type,
        'The person age is outside the range of 18 to 80. As this is not an error per se, 
        it should be viewed as a warning. The range threshold can be changed'
            as error_description,
        datediff(year, date_of_birth, current_date)::text as failing_value,
        '18 to 80' as expected_value

    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where
        not (datediff(year, date_of_birth, current_date) between 18 and 80)
        and worker_start_date >= '{{ cut_off_date }}'
),

wrong_bonus_currency as (
    select
        worker_id,
        preferred_name,
        department,
        department_top_level,
        worker_start_date,
        worker_status,
        acquired_org,
        group_name,
        'Mismatch Bonus Currency' as error_type,
        'The bonus currency does not match the base pay currency. 
        It is expected that the bonus currency is the same as the base pay currency'
            as error_description,
        bonus_currency::text as failing_value,
        base_pay_currency as expected_value

    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where
        base_pay_currency != bonus_currency
        and worker_start_date >= '{{ cut_off_date }}'
),

wrong_commission_currency as (
    select
        worker_id,
        preferred_name,
        department,
        department_top_level,
        worker_start_date,
        worker_status,
        acquired_org,
        group_name,
        'Mismatch Commission Currency' as error_type,
        'The commission currency does not match the base pay currency. 
        It is expected that the commission currency is the same as the base pay currency'
            as error_description,
        commission_currency::text as failing_value,
        commission_currency as expected_value

    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where
        base_pay_currency != commission_currency
        and worker_start_date >= '{{ cut_off_date }}'
),

has_different_countries as (
    select
        worker_id,
        preferred_name,
        department,
        department_top_level,
        worker_start_date,
        worker_status,
        acquired_org,
        group_name,
        'Mismatch Residence and Contract Countries' as error_type,
        'The residence country does not match the contract country. It is expected that the residence and contract countries are the same'
            as error_description,
        residence_country::text as failing_value,
        contract_country as expected_value

    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where
        contract_country != residence_country
        and worker_start_date >= '{{ cut_off_date }}'
),

has_conflicting_status as (
    select
        worker_id,
        preferred_name,
        department,
        department_top_level,
        worker_start_date,
        worker_status,
        acquired_org,
        group_name,
        'Conflicting Worker Status' as error_type,
        'Worker status (derived field) is "active" but the Status from Deel is Inactive ' as error_description,
        worker_status::text as failing_value,
        'terminated' as expected_value

    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where worker_status = 'active' and detailed_status = 'inactive' and worker_start_date >= '{{ cut_off_date }}'
),

ic_as_manager as (
    select
        worker_id,
        preferred_name,
        department,
        department_top_level,
        worker_start_date,
        worker_status,
        acquired_org,
        group_name,
        'IC Job Level as Manager' as error_type,
        'The worker is flagged as a Manager, but the Job Level does not correspond to a Managerial Role' as error_description,
        job_level::text as failing_value,
        'N/A' as expected_value

    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where
        job_level in ('P6', 'P5', 'P4', 'P3', 'P2', 'P1', 'S5', 'S4', 'S3', 'S2', 'S1', 'T1', 'T2', 'T3', 'T4', 'T5', 'T6') and is_manager
        and worker_start_date >= '{{ cut_off_date }}'
),

no_reports_manager as (
    select
        worker_id,
        preferred_name,
        department,
        department_top_level,
        worker_start_date,
        worker_status,
        acquired_org,
        group_name,
        'Manager Role with no Reports' as error_type,
        'The worker has a Managerial Role, but the does not have any direct reports' as error_description,
        job_level::text as failing_value,
        'N/A' as expected_value

    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where
        job_level in ('PM1', 'PM2', 'PM3', 'PM4', 'PM5', 'PM6', 'TM2', 'TM3', 'TM4', 'TM5', 'TM6') and not (is_manager)
        and worker_start_date >= '{{ cut_off_date }}'
),

currency_mismatch as (
    select
        hc.worker_id,
        hc.preferred_name,
        hc.department,
        hc.department_top_level,
        hc.worker_start_date,
        hc.worker_status,
        hc.acquired_org,
        hc.group_name,
        'Paying Currency Mismatch' as error_type,
        'The currecy that the worker is paid with is different from the currency in the HRIS table' as error_description,
        hc.base_pay_currency::text as failing_value,
        lpc.currency as expected_value

    from {{ ref('dim_deel_employees_hris_cleaned') }} as hc
        inner join last_payment_currency as lpc
            on hc.contract_id = lpc.contract_id
    where
        hc.base_pay_currency != lpc.currency
        and hc.worker_start_date >= '{{ cut_off_date }}'
),

tier_mismatch as (
    select
        worker_id,
        preferred_name,
        department,
        department_top_level,
        worker_start_date,
        worker_status,
        acquired_org,
        group_name,
        'Tier level Mismatch' as error_type,
        'The worker is in an upper tier than their manager' as error_description,
        worker_route::text as failing_value,
        manager_route as expected_value

    from manager_worker_data

    where worker_tier_count < manager_tier_count
),

-- ssn_check as (
--     select
--         worker_id,
--         preferred_name,
--         department,
--         department_top_level,
--         worker_start_date,
--         worker_status,
--         acquired_org,
--         group_name,
--         'Missing SSN' as error_type,
--         'The worker has a contract in the USA, is a full time employee and does not have a SSN set' as error_description,
--         null::text as failing_value,
--         'N/A' as expected_value

--     from {{ ref('dim_deel_employees_hris_cleaned') }}

--     where
--         contract_country = 'United States' and type = 'fte' and ssn is null
--         and worker_start_date >= '{{ cut_off_date }}'
-- ),

email_special_characters as (
    select
        worker_id,
        preferred_name,
        department,
        department_top_level,
        worker_start_date,
        worker_status,
        acquired_org,
        group_name,
        'Special Characters in Email' as error_type,
        'The worker email has some kind of special character (e.g. ã, ó, ç) which are not allowed ' as error_description,
        work_email::text as failing_value,
        'N/A' as expected_value

    from {{ ref('dim_deel_employees_hris_cleaned') }}

    where
        length(work_email) != bit_length(work_email) / 8
        and worker_start_date >= '{{ cut_off_date }}'
),

unioned_ctes as (
    {% for field in non_nullable_columns %}
        select
            worker_id,
            preferred_name,
            department,
            department_top_level,
            worker_start_date,
            worker_status,
            acquired_org,
            error_type,
            error_description,
            failing_value,
            expected_value
        from is_missing_{{ field }}
        where group_name != 'Statutory Hires'

        union all
    {% endfor %}

    {%- for field in termination_fields %}
        {% if field != "termination_end_date" %}
            select
                worker_id,
                preferred_name,
                department,
                department_top_level,
                worker_start_date,
                worker_status,
                acquired_org,
                error_type,
                error_description,
                failing_value,
                expected_value
            from {{ field }}_falsely_set
            where group_name != 'Statutory Hires'
            union all
        {% endif %}

        select
            worker_id,
            preferred_name,
            department,
            department_top_level,
            worker_start_date,
            worker_status,
            acquired_org,
            error_type,
            error_description,
            failing_value,
            expected_value
        from is_missing_{{ field }}
        where group_name != 'Statutory Hires'
        union all
    {% endfor %}

    {%- for field_name, checked_column, check_condition in values_check %}
        select
            worker_id,
            preferred_name,
            department,
            department_top_level,
            worker_start_date,
            worker_status,
            acquired_org,
            error_type,
            error_description,
            failing_value,
            expected_value
        from wrong_value_{{ field_name }}
        where group_name != 'Statutory Hires'
        union all
    {% endfor %}


    {% for field in sales_fields %}
        select
            worker_id,
            preferred_name,
            department,
            department_top_level,
            worker_start_date,
            worker_status,
            acquired_org,
            error_type,
            error_description,
            failing_value,
            expected_value
        from is_missing_{{ field }}
        where group_name != 'Statutory Hires'

        union all
    {% endfor %}

    {%- for cte in standalone_checks %}
        select
            worker_id,
            preferred_name,
            department,
            department_top_level,
            worker_start_date,
            worker_status,
            acquired_org,
            error_type,
            error_description,
            failing_value,
            expected_value
        from {{ cte }}
        where group_name != 'Statutory Hires'
        {% if not loop.last %} union all {% endif %}
    {% endfor %}
)

select
    {{ dbt_utils.generate_surrogate_key (['worker_id', 'error_type']) }} as unique_key,

    *
from unioned_ctes
