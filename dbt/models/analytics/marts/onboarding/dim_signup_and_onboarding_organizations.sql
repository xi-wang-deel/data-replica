-- dim_signup_and_onboarding_organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    unique_key = 'organization_id',
    tags = ['hourly', 'product']
) }}

-- getting all the steps
{% set steps = dbt_utils.get_column_values(
        table=ref('int_organization_onboarding_steps'),
        column='lower(current_step)',
) %}

-- getting all the onboarding steps to verify if organization has completed all of them
{% set onboarding_steps = dbt_utils.get_column_values(
        table=ref('int_organization_onboarding_steps'),
        column='lower(current_step)',
        where="checklist_type = 'set_up_basics'"
) %}

-- getting all the signup steps to verify if organization has completed all of them
{% set signup_steps = dbt_utils.get_column_values(
        table=ref('int_organization_onboarding_steps'),
        column='lower(current_step)',
        where="checklist_type = 'signup_step'"
) %}

-- getting all the deel hr steps to verify if organization has completed all of them
{% set deel_hr_steps = dbt_utils.get_column_values(
        table=ref('int_organization_onboarding_steps'),
        column='lower(current_step)',
        where="checklist_type = 'deel_hr'"
) %}

with dim_signup_and_onboarding_organization_steps as (
    select
        organization_id,
        current_step,
        checklist_type,
        current_step_completed_at,
        organization_created_at,
        profile_type
    from {{ ref('dim_signup_and_onboarding_organization_steps') }}
),

invoice_data_orgs as (
    select
        organization_id,
        min(paid_at) as first_paid_invoice_at
    from {{ ref('base_invoices') }}
    where is_paid = true
    group by 1
),

-- TODO: refactor using new checklist table 
-- Each step has a status of DONE (and a completed date)
-- When all steps are DONE, the checklist is updated with the completed date
all_signup_and_onboarding_steps as (
    select
        organization_id,
        -- looping through all steps, creating columns out of them and checking if they are completed
        {% for step in steps %}
            min(case when current_step = '{{ step }}' then current_step_completed_at end) as {{ step }}_step_at,
        {% endfor %}
        {% for step in steps %}
            iff({{ step }}_step_at is not null, true, false) as is_{{ step }}_step_completed,
        {% endfor %}
        -- checking to see if all onboarding steps are created
        iff(
            {% for step in onboarding_steps %}
                is_{{ step }}_step_completed = true
                {% if not loop.last %}
                    and
                {% endif %}
            {% endfor %}
            , true, false -- noqa: LT04
        ) as is_basic_onboarding_completed,
        iff(
            is_basic_onboarding_completed,
            greatest(
                {% for step in onboarding_steps %}
                    {{ step }}_step_at
                    {% if not loop.last %}
                        ,
                    {% endif %}
                {% endfor %}
            ),
            null
        ) as onboarding_completed_at,
        iff(
            is_basic_onboarding_completed,
            least(
                {% for step in onboarding_steps %}
                    {{ step }}_step_at
                    {% if not loop.last %}
                        ,
                    {% endif %}
                {% endfor %}
            ),
            null
        ) as onboarding_started_at,
        iff(
            {% for step in deel_hr_steps %}
                is_{{ step }}_step_completed = true
                {% if not loop.last %}
                    and
                {% endif %}
            {% endfor %}
            , true, false -- noqa: LT04
        ) as is_deel_hr_onboarding_completed,
        iff(
            is_deel_hr_onboarding_completed,
            greatest(
                {% for step in deel_hr_steps %}
                    {{ step }}_step_at
                    {% if not loop.last %}
                        ,
                    {% endif %}
                {% endfor %}
            ),
            null
        ) as deel_hr_onboarding_completed_at,
        iff(
            is_deel_hr_onboarding_completed,
            least(
                {% for step in deel_hr_steps %}
                    {{ step }}_step_at
                    {% if not loop.last %}
                        ,
                    {% endif %}
                {% endfor %}
            ),
            null
        ) as deel_hr_onboarding_started_at,
        -- Having first_profile_completed indicates an org has completed the signup
        max(current_step = 'first_profile_completed') as is_signup_completed
    from
        dim_signup_and_onboarding_organization_steps
    group by 1
),

final as (
    select distinct
        dso.organization_id,
        dso.profile_type,
        dso.organization_created_at,
        aso.first_profile_completed_step_at as signup_completed_at,
        aso.onboarding_completed_at,
        aso.deel_hr_onboarding_completed_at,
        ido.first_paid_invoice_at,
        datediff(minute, aso.onboarding_started_at, aso.onboarding_completed_at) as minutes_in_onboarding,
        aso.is_basic_onboarding_completed,
        aso.is_signup_completed,
        aso.is_deel_hr_onboarding_completed,
        case when datediff(minute, ido.first_paid_invoice_at, aso.onboarding_completed_at) <= 43200 then 'yes' end
            as activated_30days_after_onboarding,
        case when datediff(minute, ido.first_paid_invoice_at, aso.onboarding_completed_at) <= 86400 then 'yes' end
            as activated_60days_after_onboarding,
        {% for step in steps %}
            aso.{{ step }}_step_at,
        {% endfor %}
        {% for step in steps %}
            is_{{ step }}_step_completed
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from dim_signup_and_onboarding_organization_steps as dso
        left join invoice_data_orgs as ido
            on dso.organization_id = ido.organization_id
        left join all_signup_and_onboarding_steps as aso
            on dso.organization_id = aso.organization_id

-- TODO: refactor using new onboarding framework

-- where
-- removing orgs with signup not completed but onboarding is completed from before 2023, ~4000
-- not (
--     soc.signup_completed_at is null
--     and soc.onboarding_completed_at is not null
--     and soc.onboarding_completed_at < '2023-01-01'
-- )
-- removing orgs with first paid invoice before 2023 and no onboarding completed, ~900
-- and not (
--     ido.first_paid_invoice_at is not null
--     and soc.onboarding_completed_at is null
--     and ido.first_paid_invoice_at < '2023-01-01'
-- )
)

select * from final
