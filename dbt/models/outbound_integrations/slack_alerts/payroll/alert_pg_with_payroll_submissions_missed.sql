-- alert_pg_with_payroll_submissions_missed.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with payroll_groups as (
    select
        ps.payroll_settings_id,
        ps.payroll_legal_entity_id,
        gpe.legal_entity_name,
        ps.organization_id,
        'https://admin.deel.network/organizations/' || ps.organization_id || '/overview' as admin_url,
        coalesce(dgc.country_name, '') as country,
        o.name as organization_name,
        ddc.slack_user_id as csm_slack_user_id
    from {{ ref('dim_payroll_settings') }} as ps
        left join {{ ref('dim_gp_entities') }} as gpe on ps.payroll_legal_entity_id = gpe.payroll_legal_entity_id
        left join {{ ref('dim_organization') }} as o on ps.organization_id = o.organization_id
        left join {{ ref('dim_gp_countries') }} as dgc on gpe.country_code = dgc.alpha_2
        inner join {{ ref('dim_deelers_categorization') }} as ddc on o.csm_email = ddc.work_email
    where
        ps.deactivated_at is null
        and gpe.is_payroll_entity_active
        and gpe.gp_enabled_at <= current_timestamp
        and ps.experience_type = 'GP'
        and gpe.first_regular_cycle_action_state = 'COMPLETE'
),

last_two_payroll_cycles as (
    select
        payroll_settings_id,
        payroll_legal_entity_id,
        cycle_start_date,
        case
            when first_payroll_submitted_at is not null then 'Yes'
            else 'No'
        end as is_payroll_submitted
    from {{ ref('fact_payroll_cycles') }}
    where
        cycle_end_date < current_date
        and experience_type = 'GP'
        and payroll_submission_status != 'missing_calendar'
    qualify row_number() over (partition by payroll_settings_id order by cycle_end_date desc) <= 2
),

payroll_submissions as (
    select
        payroll_settings_id,
        count(case when is_payroll_submitted = 'No' then 1 end) as missed_submissions,
        max(cycle_start_date) as latest_cycle_start_date
    from last_two_payroll_cycles
    group by payroll_settings_id
),

pg_payroll_activity_status as (
    select
        '<@' || pg.csm_slack_user_id || '>\n'
        || '*:loudspeaker: This entity has missed payroll submission for two times in a row*' || '\n'
        || '>Entity: *' || pg.legal_entity_name || '*\n'
        || '>Organization: *<' || pg.admin_url || '|' || pg.organization_name || '>*\n'
        || '>Country: *' || pg.country || '*\n'
        || 'Action Needed: *Please follow-up with the client*'
            as message
    from payroll_groups as pg
        left join payroll_submissions as ps on pg.payroll_settings_id = ps.payroll_settings_id
    where ps.missed_submissions = 2
)

select message
from pg_payroll_activity_status
