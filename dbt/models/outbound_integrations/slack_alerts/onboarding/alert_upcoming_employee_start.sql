-- alert_upcoming_employee_start

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with team_leads as (
    select
        country_code,
        max(iff(assigned_role = 'Regional Team Lead', assigned_slack_user_id, null)) as team_lead_slack_user_id
    from {{ ref('dim_country_assignments') }}
    where assigned_role = 'Regional Team Lead'
    group by all
),

country_owners as (
    select
        eor.eor_contract_id,
        max(ca.assigned_slack_user_id) as country_owner_slack_user_id
    from {{ ref('dim_admin_profile_eor_contracts') }} as eor
        inner join {{ ref('dim_country_assignments') }} as ca
            on eor.admin_profile_id = ca.admin_profile_id
    group by all
),

lead_times as (
    select
        country_code,
        max(coalesce(ea_signing_lead_time, 0)) as ea_signing_lead_time
    from {{ ref('dim_eor_country_data') }}
    group by all
),

contracts_base as (
    select
        c.eor_contract_id,
        c.start_date::date as contract_start_date,
        coalesce(l.ea_signing_lead_time, 0) as ea_signing_lead_time,
        c.contract_country,
        c.worker_name,
        c.admin_dash_link,
        c.status,
        c.contract_type,
        c.has_work_visa,
        c.worker_last_login_at
    from {{ ref('dim_contracts') }} as c
        left join lead_times as l
            on c.contract_country = l.country_code
    where
        c.status not in ('in_progress', 'user_cancelled', 'cancelled', 'rejected', 'completed')
        and c.contract_type = 'eor'
        and not c.has_work_visa
        and c.worker_last_login_at is not null
        and c.organization_id not in (3536, 220727)
),

contracts as (
    select *
    from contracts_base
    where contract_start_date = {{ add_minutes_excluding_weekends('current_date', '(1 + ea_signing_lead_time) * 1440') }}
),

joined as (
    select
        c.*,
        co.country_owner_slack_user_id,
        tl.team_lead_slack_user_id
    from contracts as c
        left join country_owners as co
            on c.eor_contract_id = co.eor_contract_id
        left join team_leads as tl
            on c.contract_country = tl.country_code
),

final_message as (
    select
        contract_country,
        array_agg(distinct '<@' || country_owner_slack_user_id || '>') as all_country_owners,
        max(team_lead_slack_user_id) as team_lead_slack_user_id,
        array_agg(
            '• ' || worker_name || ' - ' || admin_dash_link
            || iff(country_owner_slack_user_id is not null, ' (<@' || country_owner_slack_user_id || '>)', '')
        ) as employee_lines,
        min(contract_start_date) as start_date
    from joined
    group by contract_country
)

select
    '*🔔 Upcoming Employee Start Alert | Country: '
    || contract_country
    || ' :flag-' || lower(contract_country) || ': | Start Date: '
    || to_char(start_date, 'YYYY-MM-DD') || '*'

    || '

' || array_to_string(all_country_owners, ', ')
    || ', please review and support the employees below to ensure all onboarding steps are in place in time for their start date.
Cc: <@' || team_lead_slack_user_id || '>

' || array_to_string(employee_lines, '\n') as slack_message
from final_message
