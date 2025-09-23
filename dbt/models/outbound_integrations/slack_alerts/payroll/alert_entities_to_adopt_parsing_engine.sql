-- alert_entities_to_adopt_parsing_engine.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with pim_emails as (
    select distinct
        legal_entity_id,
        assigned_role,
        assigned_email as pim_email
    from {{ ref('int_entity_assignments_activity') }}
    where
        is_most_recent_non_deleted = true
        and is_month_last_day_or_now = 1
        and assigned_role = 'PIM'
),

/* Hard coding SlacK User Ids that are not in dim_deelers_information because they're not internal users*/
hard_coded_slack_user_ids as (
    select
        'nick.smits@deel.com' as work_email,
        'U0817JXKL3F' as pim_slack_user_id
    union all
    select
        'rhona.roubal@deel.com' as work_email,
        'U07UESMJS3V' as pim_slack_user_id
    union all
    select
        'marimuthu.amuthavelli@deel.com' as work_email,
        'U07T5MS3HL0' as pim_slack_user_id
    union all
    select
        'linda.slingerland@deel.com' as work_email,
        'U0837KSUM18' as pim_slack_user_id
    union all
    select
        'josipa.mikelic@deel.com' as work_email,
        'U06MCAS4U9M' as pim_slack_user_id
    union all
    select
        'marina.christou@deel.com' as work_email,
        'U07UNBF2HV3' as pim_slack_user_id
),

join_entity_pim_and_slack_user as (
    select
        coalesce(ddc.slack_user_id, hcsui.pim_slack_user_id) as pim_slack_user_id,
        gpe.legal_entity_name as entity_name,
        gpe.payroll_legal_entity_id as entity_id,
        gpe.country_code as country,
        gpe.gp_enabled_at::date as entity_gp_enabled_date,
        gpe.first_parallel_payroll_cycle_generated_at::date,
        gpe.first_regular_payroll_cycle_generated_at::date as expected_go_live_date
    from {{ ref('dim_gp_entities') }} as gpe
        left join {{ ref('fact_entity_implementation_tasks') }} as pit
            on gpe.payroll_legal_entity_id = pit.legal_entity_id
        left join pim_emails as pe
            on gpe.payroll_legal_entity_id = pe.legal_entity_id
        left join {{ ref('dim_deelers_information') }} as ddc
            on pe.pim_email = ddc.work_email
        left join hard_coded_slack_user_ids as hcsui
            on pe.pim_email = hcsui.work_email
    where
        gpe.gp_enabled_at is not null
        and gpe.is_payroll_entity_setting_active = true
        and pit.task_type = 'upload_documents'
        and pit.task_status = 'COMPLETED'
        and pit.task_completed_at::date = current_date - interval '2 days'
        and pit.task_completed_at::date <= expected_go_live_date
        and gpe.entity_pim is not null
),

slack_alert as (
    select
        array_agg(distinct pim_slack_user_id) within group (order by pim_slack_user_id) as pim_slack_user_id,
        entity_name,
        entity_id,
        country,
        entity_gp_enabled_date,
        expected_go_live_date
    from join_entity_pim_and_slack_user
    group by all
)

select *
from slack_alert
