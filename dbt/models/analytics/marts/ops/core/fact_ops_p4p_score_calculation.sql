--fact_ops_p4p_score_calculation.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['daily']
) }}

{#
This model contains one row for each employee and month,
with the total score combining all KPIs, and an array with each individual KPI contibution to the total score.

#}

with

-- Get deelers information
deelers_information as (
    select * from {{ ref('dim_deelers_information') }}
),

-- Get raw metrics
metrics as (
    select * from {{ ref('int_ops_p4p_individual_metrics') }}
),

-- Get P4P manager ratings
manager_ratings as (
    select * from {{ ref('stg_google_sheets_deel__ops_p4p_manager_ratings') }}
),

-- Sheet with KPIs config, assignment and scoring logic
ops_kpis as (
    select * from {{ ref('stg_google_sheets_deel__ops_p4p_performance_kpis') }}
),

-- Get all KPI IDs
{% set kpi_names = dbt_utils.get_column_values(
    table=ref('stg_google_sheets_deel__ops_p4p_performance_kpis'),
    column='kpi_id',
) %}

-- Check if the KPI ID is available from the metrics model, to prevent failed runs
{% set available_kpis = dbt_utils.get_filtered_columns_in_relation(
    from=ref('int_ops_p4p_individual_metrics'),
    except=["employee_email", "reporting_month"]
) %}

-- Filter available KPIs (manually add manager rating)
{% set filtered_kpis = ['manager_rating'] %}
{% for kpi in kpi_names %}
    {% if kpi.upper() in available_kpis %}
        {% do filtered_kpis.append(kpi) %}
    {% endif %}
{% endfor %}

-- Filter manager ratings to include only valid ones (submitter of the rating must be in manager route)
valid_manager_ratings as (
    select
        mr.employee_email as employee_email,
        mr.rating_month as reporting_month,
        mr.manager_rating
    from manager_ratings as mr
        -- Join on employee to get employee's manager route
        left join deelers_information as deeler
            on mr.employee_email = deeler.work_email
        -- Join again on manager's email to get the manager name
        left join deelers_information as submitter
            on mr.submitter_email = submitter.work_email
    where array_contains(submitter.preferred_name::variant, split(deeler.manager_route, ' / ')) -- Submitter of the rating must be one of the managers in the route
    qualify row_number() over (partition by mr.employee_email, mr.rating_month order by mr.submitted_at desc) = 1 -- Get only last rating per employee and month
),


-- Join metrics with manager ratings, and with deelers information to get team and manager information
all_metrics_with_roles as (
    select
        m.*,
        valid_manager_ratings.manager_rating as manager_rating,
        deelers_information.preferred_name as employee_name,
        deelers_information.job_title as employee_role,
        deelers_information.manager_work_email as manager_email,
        deelers_information.manager_preferred_name as manager_name,
        deelers_information.manager_route as manager_route,
        deelers_information.department as team,
        deelers_information.department_route as team_route
    from
        metrics as m
        left join valid_manager_ratings
            on
                m.employee_email = valid_manager_ratings.employee_email
                and m.reporting_month = valid_manager_ratings.reporting_month
        left join deelers_information on m.employee_email = deelers_information.work_email
),

-- Pivot the metrics to have one row for employee, month and KPI
metrics_pivoted as (
    select
        employee_email,
        employee_name,
        employee_role,
        reporting_month,
        manager_email,
        manager_name,
        manager_route,
        team,
        team_route,
        lower(kpi_id) as kpi_id,
        kpi_value
    from
        all_metrics_with_roles
        unpivot include nulls (
            kpi_value for kpi_id in (
                {% for kpi in filtered_kpis %}
                    {{ kpi }}{% if not loop.last %}, {% endif %}
                {% endfor %}
            )
        )
),

-- Join metrics with the config sheet for each performance period and assignment
metrics_config as (
    select
        m.employee_email,
        m.employee_name,
        m.reporting_month,
        m.manager_name,
        m.manager_route,
        iff(k.subteam is null, k.team, concat(k.team, ' - ', k.subteam)) as team, -- If subteam is defined, use "team - subteam"
        m.team_route,
        m.kpi_id,
        iff(k.kpi_category = 'Productivity', coalesce(m.kpi_value, 0), m.kpi_value) as kpi_value, -- For productivity KPIs, treat missing values as 0
        k.score_id,
        k.kpi_name,
        k.description as kpi_description,
        k.kpi_source,
        k.kpi_category,
        k.kpi_unit_type,
        k.scoring_weight,
        k.threshold_type,
        k.low_threshold,
        k.high_threshold,
        k.strategy
    from metrics_pivoted as m
        -- Inner Join on KPI, and date to apply the scoring logic
        inner join ops_kpis as k
            on
                m.kpi_id = k.kpi_id
                and m.reporting_month between coalesce(k.valid_from, '2025-07-01') and coalesce(k.valid_to, current_date) -- Inclusive range
                -- KPIs can be assigned to roles, manager(s) direct reports, or specific employees (using work email), and this is set on the KPI config sheet
                and case
                -- If KPI is assigned to role(s), join by team and employee role
                    when
                        k.kpi_assignment_type = 'Role'
                        then m.team = k.team and array_contains(m.employee_role::variant, split(k.kpi_assignment_id, ','))
                    -- If KPI is assigned to email(s), join by employee email
                    when k.kpi_assignment_type = 'Email' then array_contains(m.employee_email::variant, split(k.kpi_assignment_id, ','))
                    -- If KPI is assigned to manager(s), join by manager to get direct reports
                    when k.kpi_assignment_type = 'Manager Email' then array_contains(m.manager_email::variant, split(k.kpi_assignment_id, ','))
                end
                -- Exclude provided emails from the KPI assignment group
                and (
                    k.kpi_assignment_exclude_email is null
                    or not array_contains(m.employee_email::variant, split(k.kpi_assignment_exclude_email, ','))
                )
),

-- Calculate percentile values based on metrics_config
{% set percentiles = [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9] %}

percentile_thresholds as (
    {% for p in percentiles %}
        (select
            reporting_month,
            score_id, -- Percentiles are calculated for that given assignment group (score_id)
            {{ p }} as percentile,
            percentile_cont({{ p }}) within group (order by kpi_value) as value
        from metrics_config
        group by reporting_month, score_id)
        {% if not loop.last %}union all{% endif %}
    {% endfor %}
),

-- Apply dynamic thresholds by joining percentiles to metrics_config
metrics_config_with_thresholds as (
    select
        mc.*,
        -- Dynamic low_threshold using join
        iff(mc.threshold_type = 'Percentile', low_pctl.value, mc.low_threshold) as low_threshold_dynamic,
        -- Dynamic high_threshold using join
        iff(mc.threshold_type = 'Percentile', high_pctl.value, mc.high_threshold) as high_threshold_dynamic
    from metrics_config as mc
        -- Left join for low threshold percentiles
        left join percentile_thresholds as low_pctl
            on
                mc.threshold_type = 'Percentile'
                and mc.reporting_month = low_pctl.reporting_month
                and mc.score_id = low_pctl.score_id
                and mc.low_threshold = low_pctl.percentile
        -- Left join for high threshold percentiles
        left join percentile_thresholds as high_pctl
            on
                mc.threshold_type = 'Percentile'
                and mc.reporting_month = high_pctl.reporting_month
                and mc.score_id = high_pctl.score_id
                and mc.high_threshold = high_pctl.percentile
),

-- Calculate the scores using logic and thresholds for each KPI, defined in the sheet
score_calculation as (
    select
        employee_email,
        employee_name,
        reporting_month,
        manager_name,
        manager_route,
        team,
        team_route,
        kpi_id,
        kpi_value,
        kpi_name,
        kpi_description,
        kpi_source,
        kpi_category,
        kpi_unit_type,
        strategy,
        scoring_weight,
        threshold_type,
        low_threshold,
        high_threshold,
        low_threshold_dynamic,
        high_threshold_dynamic,
        case
            -- If strategy is 'Increase', the score is higher for higher values
            when strategy = 'Increase' and kpi_value >= high_threshold_dynamic then 100 * scoring_weight
            when strategy = 'Increase' and kpi_value <= low_threshold_dynamic then -100 * scoring_weight
            when
                strategy = 'Increase' and kpi_value > low_threshold_dynamic and kpi_value < high_threshold_dynamic
                then
                    (kpi_value - low_threshold_dynamic)
                    * scoring_weight
                    * 100
                    / nullif(high_threshold_dynamic - low_threshold_dynamic, 0)
            -- If strategy is 'Decrease', the score is higher for lower values
            when strategy = 'Decrease' and kpi_value <= high_threshold_dynamic then 100 * scoring_weight
            when strategy = 'Decrease' and kpi_value >= low_threshold_dynamic then -100 * scoring_weight
            when
                strategy = 'Decrease' and kpi_value < low_threshold_dynamic and kpi_value > high_threshold_dynamic
                then
                    -(kpi_value - low_threshold_dynamic)
                    * scoring_weight
                    * 100
                    / nullif(low_threshold_dynamic - high_threshold_dynamic, 0)
        end as kpi_score,
        {{ dbt_utils.generate_surrogate_key(['employee_email', 'reporting_month', 'score_id']) }} as scoring_instance
    from metrics_config_with_thresholds
),

-- Aggregate data again based on employee and month, with one object array containing each KPI contribution to the total score
final as (
    select
        employee_email,
        employee_name,
        reporting_month,
        manager_name,
        manager_route,
        team,
        team_route,
        sum(kpi_score) as total_score,
        array_agg(object_construct(
            'kpi_id', kpi_id,
            'kpi_name', kpi_name,
            'kpi_description', kpi_description,
            'kpi_source', kpi_source,
            'kpi_category', kpi_category,
            'kpi_unit_type', kpi_unit_type,
            'kpi_value', kpi_value,
            'scoring_weight', scoring_weight,
            'threshold_type', threshold_type,
            'low_threshold', low_threshold,
            'high_threshold', high_threshold,
            'low_threshold_dynamic', low_threshold_dynamic,
            'high_threshold_dynamic', high_threshold_dynamic,
            'kpi_strategy', strategy,
            'kpi_score', kpi_score,
            'scoring_instance', scoring_instance
        )) as kpi_scores,
        {{ dbt_utils.generate_surrogate_key(['employee_email', 'reporting_month']) }} as unique_key
    from score_calculation
    group by
        all
)

select * from final
