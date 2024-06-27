-- dim_signup_and_onboarding_organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    unique_key = 'entity_id',
    tags = ['hourly', 'product']
) }}

-- getting all the steps
{% set steps = dbt_utils.get_column_values(
        table=ref('int_entity_onboarding_steps'),
        column='lower(current_step)',
) %}

-- getting all the global payroll steps to verify if entity has completed all of them
{% set payroll_steps = dbt_utils.get_column_values(
        table=ref('int_entity_onboarding_steps'),
        column='lower(current_step)',
        where="checklist_type = 'global_payroll'"
) %}

with dim_signup_and_onboarding_entity_steps as (
    select
        entity_id,
        organization_id,
        current_step,
        checklist_type,
        current_step_completed_at,
        entity_created_at,
        organization_created_at,
        profile_type
    from {{ ref('dim_signup_and_onboarding_entity_steps') }}
),

all_signup_and_onboarding_steps as (
    select
        entity_id,
        -- looping through all steps, creating columns out of them and checking if they are completed
        {% for step in steps %}
            min(case when current_step = '{{ step }}' then current_step_completed_at end) as {{ step }}_step_at,
        {% endfor %}
        {% for step in steps %}
            iff({{ step }}_step_at is not null, true, false) as is_{{ step }}_step_completed,
        {% endfor %}
        iff(
            {% for step in payroll_steps %}
                is_{{ step }}_step_completed = true
                {% if not loop.last %}
                    and
                {% endif %}
            {% endfor %}
            , true, false -- noqa: LT04
        ) as is_global_payroll_onboarding_completed,
        iff(
            is_global_payroll_onboarding_completed,
            greatest(
                {% for step in payroll_steps %}
                    {{ step }}_step_at
                    {% if not loop.last %}
                        ,
                    {% endif %}
                {% endfor %}
            ),
            null
        ) as global_payroll_onboarding_completed_at,
        iff(
            is_global_payroll_onboarding_completed,
            least(
                {% for step in payroll_steps %}
                    {{ step }}_step_at
                    {% if not loop.last %}
                        ,
                    {% endif %}
                {% endfor %}
            ),
            null
        ) as global_payroll_onboarding_started_at
    from
        dim_signup_and_onboarding_entity_steps
    group by 1
),

final as (
    select distinct
        dso.entity_id,
        dso.organization_id,
        dso.profile_type,
        dso.checklist_type,
        dso.entity_created_at,
        dso.organization_created_at,
        aso.is_global_payroll_onboarding_completed,
        aso.global_payroll_onboarding_completed_at,
        aso.global_payroll_onboarding_started_at,
        {% for step in steps %}
            aso.{{ step }}_step_at,
        {% endfor %}
        {% for step in steps %}
            is_{{ step }}_step_completed
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from dim_signup_and_onboarding_entity_steps as dso
        left join all_signup_and_onboarding_steps as aso
            on dso.entity_id = aso.entity_id
)

select * from final
