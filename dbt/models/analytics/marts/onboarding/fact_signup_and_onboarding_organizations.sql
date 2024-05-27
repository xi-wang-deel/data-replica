-- fact_signup_and_onboarding_organizations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

{% set steps = dbt_utils.get_column_values(
        table=ref('stg_deel_public__organization_events'),
        column='onboarding_step',
        where="event_type = 'ONBOARDING_STEP_COMPLETED'"
) %}

{% set onboarding_steps = dbt_utils.get_column_values(
        table=ref('int_organization_onboarding_steps'),
        column='current_step',
        where="signup_or_onboarding_step = 'onboarding_step'"
) %}

with dim_signup_and_onboarding_steps_organizations as (
    select *
    from {{ ref('dim_signup_and_onboarding_steps_organizations') }}
),

invoice_data_orgs as (
    select
        organization_id,
        min(paid_at) as first_paid_invoice_at
    from {{ ref('base_invoices') }}
    where is_paid = true
    group by 1
),

signup_and_onboarding_completed_at as (
    select
        organization_id,
        max(case when current_step = upper('first_profile_completed') then current_step_completed_datetime end) as signup_completed_datetime,
        max(case when current_step = upper('onboarding_completed') then current_step_completed_datetime end) as onboarding_completed_datetime,
        datediff(minute, signup_completed_datetime, onboarding_completed_datetime) as minutes_in_onboarding
    from dim_signup_and_onboarding_steps_organizations
    group by 1
),

completed_signup_but_no_onboarding_started as (
    select
        organization_id,
        count(case when current_step = upper('first_profile_completed') then current_step end) as signup_completed,
        count(case when signup_or_onboarding_step = 'onboarding_step' then current_step end) as onboarding_steps,
        true as completed_signup_no_onboarding_started
    from dim_signup_and_onboarding_steps_organizations
    group by 1
    having onboarding_steps = 0 and signup_completed = 1
),

all_signup_and_onboarding_steps as (
    select
        organization_id,
        -- looping through all steps, creating columns out of them and checking if they are completed
        {% for step in steps %}
            min(case when current_step = '{{ step }}' then current_step_completed_datetime end) as {{ step }}_step_datetime,
        {% endfor %}
        {% for step in steps %}
            iff({{ step }}_step_datetime is not null, true, false) as is_{{ step }}_step_completed,
        {% endfor %}
        -- checking to see if all onboarding steps are created
        iff(
            {% for step in onboarding_steps %}
                is_{{ step }}_step_completed = true
                {% if not loop.last %}
                    AND
                {% endif %}
            {% endfor %}
            , true, false -- noqa: LT04
        ) as all_onboarding_steps_completed
    from
        dim_signup_and_onboarding_steps_organizations
    group by 1
),

remove_orgs_with_deel_accounts as (
    select distinct org.organization_id
    from {{ ref('dim_user') }} as user
        left join {{ ref('stg_deel_public__profile') }} as profile
            on user.user_id = profile.user_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on profile.last_organization_id = org.organization_id
    where
        (contains(user.email, 'deel.com') or contains(user.email, 'deel.wtf'))
        and org.organization_id is not null
        and profile.profile_type = 'client'
),

final as (
    select distinct
        dso.organization_id,
        dso.created_date,
        dso.profile_type,
        soc.signup_completed_datetime,
        soc.onboarding_completed_datetime,
        ido.first_paid_invoice_at,
        soc.minutes_in_onboarding,
        case when datediff(minute, ido.first_paid_invoice_at, soc.onboarding_completed_datetime) <= 43200 then 'yes' end
            as activated_30days_after_onboarding,
        case when datediff(minute, ido.first_paid_invoice_at, soc.onboarding_completed_datetime) <= 86400 then 'yes' end
            as activated_60days_after_onboarding,
        nos.completed_signup_no_onboarding_started,
        {% for step in steps %}
            aso.{{ step }}_step_datetime,
        {% endfor %}
        {% for step in steps %}
            is_{{ step }}_step_completed
            {% if not loop.last %}
                    ,
                {% endif %}
        {% endfor %}
    from dim_signup_and_onboarding_steps_organizations as dso
        left join signup_and_onboarding_completed_at as soc
            on dso.organization_id = soc.organization_id
        left join invoice_data_orgs as ido
            on dso.organization_id = ido.organization_id
        left join completed_signup_but_no_onboarding_started as nos
            on dso.organization_id = nos.organization_id
        left join all_signup_and_onboarding_steps as aso
            on dso.organization_id = aso.organization_id
    -- removing orgs with deel client accounts (not created by a deel user and test accounts)
    where
        dso.organization_id not in (select organization_id from remove_orgs_with_deel_accounts)
        -- removing orgs with signup not completed but onboarding is completed from before 2023, ~4000
        and not (
            soc.signup_completed_datetime is null
            and soc.onboarding_completed_datetime is not null
            and soc.onboarding_completed_datetime < '2023-01-01'
        )
        -- removing orgs with first paid invoice before 2023 and no onboarding completed, ~900
        and not (
            ido.first_paid_invoice_at is not null
            and soc.onboarding_completed_datetime is null
            and ido.first_paid_invoice_at < '2023-01-01'
        )
)

select * from final
