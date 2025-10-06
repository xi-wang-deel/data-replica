-- cs_tech_stack_current.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['bi_daily']
  )
}}

{% set provider_columns = [
    'hris_provider',
    'contractor_eor_provider',
    'global_payroll_provider',
    'domestic_payroll_provider',
    'applicant_tracking_provider'
] %}

with ts_daily_snapshot as (
    select
        organization_id,
        reporting_date,
        {% for provider in provider_columns %}
            {{ provider }}_final,
            {{ provider }}_final_clean
        {% if not loop.last %},{% endif %}
        {% endfor %}
    from {{ ref('int_tech_stack_score') }}
),

ts_current_snapshot as (
    select *
    from ts_daily_snapshot
    qualify row_number() over (partition by organization_id order by reporting_date desc) = 1
),

last_updates as (
    select
        current_ts.organization_id,
        {% for provider in provider_columns %}
            max(case
                when current_ts.{{ provider }}_final is distinct from previous_ts.{{ provider }}_final
                    then previous_ts.reporting_date
            end) as last_{{ provider }}_update
        {% if not loop.last %},{% endif %}
        {% endfor %}
    from ts_current_snapshot as current_ts
        left join ts_daily_snapshot as previous_ts
            on
                current_ts.organization_id = previous_ts.organization_id
                and current_ts.reporting_date > previous_ts.reporting_date
    group by 1
),

calculation as (
    select
        c.organization_id,
        c.reporting_date,
        {% for provider in provider_columns %}
            c.{{ provider }}_final,
            u.last_{{ provider }}_update,
        {% endfor %}
        {% for provider in provider_columns %}
            datediff(day, u.last_{{ provider }}_update, c.reporting_date) as days_since_last_{{ provider }}_update,
            iff(
                days_since_last_{{ provider }}_update >= 180
                or u.last_{{ provider }}_update is null
                or c.{{ provider }}_final_clean = '(missing)',
                true,
                false
            ) as is_last_{{ provider }}_update_more_than_6_months_old_or_missing,
        {% endfor %}
        (
            {% for provider in provider_columns %}
                is_last_{{ provider }}_update_more_than_6_months_old_or_missing
                {% if not loop.last %} or {% endif %}
            {% endfor %}
        ) as has_any_field_more_than_6_months_old_or_missing,
        (
            {% for provider in provider_columns %}
                not is_last_{{ provider }}_update_more_than_6_months_old_or_missing
                {% if not loop.last %} and {% endif %}
            {% endfor %}
        ) as has_all_fields_less_than_6_months_old
    from ts_current_snapshot as c
        left join last_updates as u
            on c.organization_id = u.organization_id
),

final as (
    select
        -- pk
        organization_id,
        -- dates
        reporting_date as current_reporting_date,
        -- current provider values
        hris_provider_final,
        contractor_eor_provider_final,
        global_payroll_provider_final,
        domestic_payroll_provider_final,
        applicant_tracking_provider_final,
        -- last update dates
        last_hris_provider_update,
        last_contractor_eor_provider_update,
        last_global_payroll_provider_update,
        last_domestic_payroll_provider_update,
        last_applicant_tracking_provider_update,
        -- numerics
        days_since_last_hris_provider_update,
        days_since_last_contractor_eor_provider_update,
        days_since_last_global_payroll_provider_update,
        days_since_last_domestic_payroll_provider_update,
        days_since_last_applicant_tracking_provider_update,
        -- boolean
        is_last_hris_provider_update_more_than_6_months_old_or_missing,
        is_last_contractor_eor_provider_update_more_than_6_months_old_or_missing,
        is_last_global_payroll_provider_update_more_than_6_months_old_or_missing,
        is_last_domestic_payroll_provider_update_more_than_6_months_old_or_missing,
        is_last_applicant_tracking_provider_update_more_than_6_months_old_or_missing,
        has_any_field_more_than_6_months_old_or_missing,
        has_all_fields_less_than_6_months_old
    from calculation
)

select *
from final
