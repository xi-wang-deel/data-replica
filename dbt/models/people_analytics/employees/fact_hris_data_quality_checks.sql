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

/*
Mappings:
First element: SSOT Value, Second element: Corresponding HRIS Value. 
When the second element has only 1 item, finish the entry with a comma (See 'Inactive' example)
*/

{%- set ns = namespace(status_condition = "", type_condition = "", ) %}
{%set added_columns = ["work_email","worker_number"] %}
{%- set worker_status_mapping = 
    [
      (('ACTIVE'),('active', 'offboarding', 'draft', 'Pending invite', 'Quote Requires Changes', 'onboarding_overdue', 'invited')),
      (('ACCEPTED'), ('onboarding','Ready to start')),
      (('TERMINATED'), ('inactive',))
    ]
  -%}

{%- set contract_type_mapping =
    [
      (('Salaried, full-time'),('hris', 'gp', 'eor')),
      (('Fixed rate'), ('ic','cmod')),
    ]
  -%}

{%- for item in contract_type_mapping %}
  {%- set ns.type_condition %}
  {{ns.type_condition}} 
(ssot_value = '{{item[0]}}' and hris_value {%- if (item[1] | length) == 1 %} != '{{item[1][0]}}' {%- else %} not in {{item[1]}} {%- endif %})
  {%- if not loop.last %} OR {%- endif %}
 {%- endset %}
{%- endfor %}

  {%- for item in worker_status_mapping %}
  {%- set ns.status_condition %}
  {{ns.status_condition}} 
(ssot_value = '{{item[0]}}' and hris_value {%- if (item[1] | length) == 1 %} != '{{item[1][0]}}' {%- else %} not in {{item[1]}} {%- endif %})
  {%- if not loop.last %} OR {%- endif %}
 {%- endset %}
{%- endfor %}


/* --- How to set the columns to check variable ---
The first entry of the element is the ssot column name
The second one is the hris equivalent column name
The third one is the where condition to consider a entry wrong, if not the standard (just checking different values)
If the column needs the standard where condition, just add "" to the third entry
For the columns that can have null values, be aware to use equal_null function instead of comparing the entries with !=
*/

-- rehires excluded in the final cte, no need to get the min start date yet
{%- set columns_to_check = 
    [
("acquired_org","acquired_org","not(equal_null(trim(ssot_value), trim(hris_value)))"),
("address_line_1_2","street",""),
("base_comp","base_annual_compensation","abs(( hris_value - coalesce(try_cast(ssot_value as number), 0))) >= 1"),
("country","contract_country",""),
("country_code","contract_country_code",""),
("currency_code","base_pay_currency",""),
("title","job_title","lower(trim(ssot_value)) != lower(trim(hris_value))"),
("start_date","start_date","to_varchar(to_date(ssot_value, 'MM/DD/YYYY'), 'YYYY-MM-DD') != trim(hris_value::varchar)"),
("teams","team_name",""),
("personal_email","personal_email","lower(trim(ssot_value)) != lower(trim(hris_value))"),
("ats_req_number","ats_request_number",""),
("source_ats","source_ats",""),
("rehire","is_rehire","not(equal_null(trim(hris_value), substr(ssot_value,1,3))) and not(ssot_value is null and hris_value = false)"),
("referred_by","referred_by","(not(equal_null(trim(ssot_value), trim(hris_value))) and ssot_value != '#N/A ()') or (ssot_value = '#N/A ()' and hris_value is not null)"),
("status","status",ns.status_condition),
("type","contract_type_main",ns.type_condition),
("date_of_birth","date_of_birth","to_varchar(to_date(ssot_value, 'MM/DD/YYYY'), 'YYYY-MM-DD') != trim(hris.date_of_birth::varchar)"),
("city", "city",""),
("org_department", "department",""),
("finance_department", "finance_department",""),
("dietary_restrictions", "dietary_restrictions","not(equal_null(regexp_replace(ssot_value, '\\s+', ' '), regexp_replace(hris_value, '\\s+', ' ')))"),
("end_date", "termination_end_date","not(equal_null(to_varchar(to_date(ssot_value, 'MM/DD/YYYY'), 'YYYY-MM-DD'), trim(hris_value::varchar)))"),
("full_address", "full_address","(lower(replace(trim(replace(trim(ssot_value),',')),'  ', ' ')) != lower(replace(trim(replace(left(hris_value, length(hris_value) - 4),',')),'  ', ' ' )))"),
("identified_gender", "gender",""),
("is_a_manager", "is_manager",""),
("legal_entity", "legal_entity_name","lower(trim(ssot_value)) != lower(trim(hris_value))"),
("level", "seniority_level",""),
("manager_email", "manager_work_email","lower(trim(ssot_value)) != lower(trim(hris_value))"),
("manager_worker_id", "manager_worker_id",""),
("original_start_date_m_a", "original_start_date",""),
("passport_number_or_id_number", "passport_number","not(equal_null(lower(trim(ssot_value)), lower(trim(hris_value))))"),
("phone_number", "phone_number","regexp_replace(ssot_value, '[^0-9]', '', 1, 0) != regexp_replace(hris_value, '[^0-9]', '', 1, 0)"),
("preferred_first_name", "preferred_first_name",""),
("preferred_full_name", "preferred_name",""),
("preferred_last_name", "preferred_last_name",""),
("region", "region",""),
("sales_product_line", "sales_product_line",""),
("sales_region", "sales_region",""),
("sales_sales_team", "sales_team","not(equal_null(lower(trim(ssot_value)),lower(trim(hris_value))))"),
("sales_segment", "sales_segment",""),
("severance_amount", "hris_termination_severance_amount",""),
("ssn_tid", "ssn","not(equal_null(replace(trim(ssot_value),'-'),replace(trim(hris_value),'-')))"),
("state_code", "state_province",""),
("t_shirt_size", "tshirt_size",""),
("termination_details", "hris_termination_additional_details",""),
("termination_impact", "termination_impact","not(equal_null(lower(trim(ssot_value)),lower(trim(hris_value))))"),
("termination_reason_code", "termination_reason",""),
("termination_type", "termination_type","not(equal_null(lower(trim(ssot_value)),lower(trim(hris_value))))"),
("timezone_utc", "timezone",""),
("what_is_your_gender_", "gender",""),
("what_is_your_race_ethnicity_", "ethnicity",""),
("work_email", "work_email","lower(trim(ssot_value)) != lower(trim(hris_value))"),
("worker_number", "worker_id",""),
("currency_code", "bonus_currency","not(equal_null(lower(trim(ssot_value)), lower(trim(hris_value)))) and hris_value is not null"),
("currency_code", "commission_currency","not(equal_null(lower(trim(ssot_value)), lower(trim(hris_value)))) and hris_value is not null"),
("target_annual_bonus","target_annual_bonus","abs((coalesce(hris_value,0) - coalesce(try_cast(ssot_value as number), 0))) >= 1"),
("on_target_commission","on_target_commission","abs((coalesce(hris_value,0) - coalesce(try_cast(ssot_value as number), 0))) >= 1"),
("target_annual_bonus_","target_annual_bonus_pct_base_pay","abs((coalesce(hris_value,0) - coalesce(try_cast(ssot_value as number), 0))) >= 0.1"),
("commission_split","commission_pct_base_pay","abs((coalesce(hris_value,0) - coalesce(try_cast(ssot_value as number), 0))) >= 0.1"),
("nationality","nationality",""),
("eligible_for_rehire","hris_is_eligible_for_rehire","not(equal_null(to_boolean(ssot_value), hris_value))"),
("tenure_days","tenure_days",""),
("tenure_months","tenure_months",""),
("tenure_years","tenure_years","")
    ]
    -%}
----------------
/* can be null columns should have the columns where the values
are allowed to be null, with the ssot column name.
Any other column outside this variable would be added to the check
if its value is a null
*/
{%- set can_be_null_columns =
    [
      "acquired_org",
      "source_ats",
      "rehire",
      "referred_by",
      "end_date",
      "identified_gender",
      "original_start_date_m_a",
      "severance_amount",
      "termination_details",
      "termination_impact",
      "termination_reason_code",
      "termination_type",
      "dietary_restrictions",
      "t_shirt_size",
      "passport_number_or_id_number",
      "sales_product_line",
      "sales_region",
      "sales_sales_team",
      "sales_segment",
      "ssn_tid",
      "what_is_your_gender_",
      "what_is_your_race_ethnicity_",
      "state_province_prefecture",
      "target_annual_bonus_",
      "commission_split",
      "on_target_commission",
      "target_annual_bonus",
      "eligible_for_rehire"

    ]
    %}

with rehires_or_not_valid_ids AS (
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
),

filtered_ssot_data AS ( --filter out entries with both worker number and email invalid
  select 
  work_email,
  worker_number,
  {%- for ssot_column, hris_column, condition in columns_to_check %}
    {%- if ssot_column not in added_columns %}
    {{ssot_column}}{%- if not loop.last %}, {% set added_columns = added_columns.append(ssot_column) %}
    {%- endif %}
  {%- endif %}
  {%- endfor %} 
  from people_analytics_raw.google_sheets.hris_ssot_spreadsheet
  where (coalesce(work_email,'.@deel.com') != '.@deel.com' or (worker_number is not null and worker_number != 'ANS'))
and
        worker_number not in (
            select worker_number
            from
                rehires_or_not_valid_ids
        )
),

{%- for ssot_column, hris_column, condition in columns_to_check %}
 {%- if ssot_column != 'currency_code' %} {# currency code is an exception column that will be compared to more than one column from HRIS #}
 {{ssot_column | lower}}_check 
 {%- else %}
{{hris_column | lower}}_check 
{%- endif %} as (
    select
    distinct 
        hris.worker_id::varchar as worker_id,
        ssot.work_email as ssot_email,
        hris.work_email as hris_email,
        hris.contract_oid,
        hris.preferred_name,
        hris.is_worker_active,
        hris.contract_type_main,
{%- if ssot_column != 'currency_code' %} {# currency code is an exception column that will be compared to more than one column from HRIS #}
        '{{ssot_column | lower}}_check'
{%- else %}
        '{{hris_column | lower}}_check'
{%- endif %} as data_check_name,
        ssot.{{ssot_column | lower}}::varchar as ssot_value,
        hris.{{hris_column | lower}}::varchar as hris_value,
        hris.acquired_org,
        hris.start_date as hris_start_date,
        (ssot_value is null) as is_ssot_null,
        (hris_value is null) as is_hris_null,
        (ssot_value is null) != (hris_value is null) as is_unique_null,
        {%- if condition == '' %}
          equal_null(trim(ssot_value) ,trim(hris_value))
        {%- else %}
          not({{condition}})
        {%- endif %} as is_entry_equal,
        {%- if ssot_column in can_be_null_columns or hris_column in ('commission_currency', 'bonus_currency')%}
        not(is_entry_equal)
        {%- else %}
        (not(is_entry_equal) or (concat(ssot_value, hris_value) is null))
        {%- endif %}
         as is_entry_wrong,
         {%- if ssot_column in can_be_null_columns %}
         True 
         {%- else %}
         False
         {%- endif %} as is_column_nullable
    from 
        {{ ref('dim_deel_employees_hris') }} as hris
        inner join filtered_ssot_data as ssot on 
        (ssot.work_email IS NOT NULL AND trim(hris.work_email) = trim(ssot.work_email)) 
     OR (ssot.worker_number IS NOT NULL AND ssot.worker_number = hris.worker_id::varchar)
     where hris.is_primary
) {%- if not loop.last -%}, {% endif %} 
{% endfor %}

, union_checks as (
    {%- for ssot_column, hris_column, _ in columns_to_check %}
    select *
    from
    {%- if ssot_column != 'currency_code' %} {# currency code is an exception column that will be compared to more than one column from HRIS #}
      {{ssot_column | lower}}_check 
    {%- else %}
      {{hris_column | lower}}_check 
    {%- endif %} 
    {%- if not loop.last %} 
    union all 
    {%- endif %}
    {%- endfor %}
),
checked_ids as (
      select distinct worker_id from union_checks
),

ssot_summary as (
     {%- for ssot_column, hris_column, _ in columns_to_check %}
    select 
    {%- if ssot_column != 'currency_code' %} {# currency code is an exception column that will be compared to more than one column from HRIS #}
      '{{ssot_column | lower}}' as column_name,
      count(*) - count({{ssot_column | lower}}) as ssot_null_count,
      count({{ssot_column | lower}}) as ssot_count
    {%- else %}
      '{{hris_column | lower}}' as column_name,
      count(*) - count({{ssot_column | lower}}) as ssot_null_count,
      count({{ssot_column | lower}}) as ssot_count
    {%- endif %} 
    from
    filtered_ssot_data
    where worker_number in (select worker_id from checked_ids)
    {%- if not loop.last %} 
    union all 
    {%- endif %}
    {%- endfor %}
),
hris_summary as (
     {%- for ssot_column, hris_column, _ in columns_to_check %}
    select 
    {%- if ssot_column != 'currency_code' %} {# currency code is an exception column that will be compared to more than one column from HRIS #}
      '{{ssot_column | lower}}' as column_name,
      count(*) - count({{hris_column | lower}}) as hris_null_count,
      count({{hris_column | lower}}) as hris_count
    {%- else %}
      '{{hris_column | lower}}' as column_name,
      count(*) - count({{hris_column | lower}}) as hris_null_count,
      count({{hris_column | lower}}) as hris_count
    {%- endif %} 
    from
{{ ref('dim_deel_employees_hris') }}
   where worker_id in (select worker_id from checked_ids)
    {%- if not loop.last %} 
    union all 
    {%- endif %}
    {%- endfor %}
),
quality_summary as (
  select replace(data_check_name,'_check','') as column_name,
    SUM(case when is_entry_equal then 1 else 0 end) as matching_entry_count,
    SUM(case when is_entry_equal then 0 else 1 end) as unmatching_entry_count,
    SUM(case when is_entry_wrong then 1 else 0 end) as wrong_data_count,
    SUM(case when is_entry_wrong then 0 else 1 end) as correct_data_count,
    from union_checks
    group by 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['worker_id','contract_oid','data_check_name'] ) }} as unique_key,
        uc.*,
        hs.column_name,
        hs.hris_count,
        hs.hris_null_count,
        ss.ssot_count,
        ss.ssot_null_count,
        qs.matching_entry_count,
        qs.unmatching_entry_count,
        qs.correct_data_count,
        qs.wrong_data_count,
        round(div0(correct_data_count,correct_data_count+wrong_data_count)*100,2) as correct_data_pct,
        round(div0(matching_entry_count,matching_entry_count+unmatching_entry_count)*100,2) as matching_data_pct,
        least('{{ last_altered_hris }}', '{{ last_altered_ssot }}')::timestamp as checked_at,

    from union_checks as uc
    left join hris_summary as hs on replace(uc.data_check_name,'_check','') = hs.column_name
    left join ssot_summary as ss on replace(uc.data_check_name,'_check','') = ss.column_name
    left join quality_summary as qs on replace(uc.data_check_name,'_check','') = qs.column_name
)

select * from final