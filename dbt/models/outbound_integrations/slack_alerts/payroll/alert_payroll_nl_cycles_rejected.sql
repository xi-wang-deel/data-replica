-- alert_payroll_nl_cycles_rejected.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with payroll_rejected_events as (
    select
        en.legal_entity_name,
        e.payroll_event_id,
        concat('https://admin.deel.network/payroll/', lower(pc.experience_type), '/cycles/', pc.payroll_event_id) as cycle_link,
        pc.payroll_legal_entity_country_code,
        pc.payroll_legal_entity_id,
        pc.cycle_start_date,
        pc.cycle_end_date,
        e.version,
        e.status,
        e.rejected_by as rejected_by_user_id,
        e.rejected_at,
        rr.cycle_change_reason,
        rr.change_reason_detail,
        p.name as rejected_by_name,
        p.email,
        ide.job_title,
        ide.deel_work_email is not null as was_rejected_by_deel
    from {{ ref('stg_deel_employment__payroll_event_versions') }} as e
        left join {{ ref('stg_deel_public__profile') }} as p
            on e.rejected_by = p.user_id
        left join {{ ref('int_deel_employees') }} as ide
            on p.profile_id = ide.deel_profile_id
        left join {{ ref('fact_payroll_cycles') }} as pc
            on e.payroll_event_id = pc.payroll_event_id
        left join {{ ref('dim_legal_entity') }} as en
            on pc.payroll_legal_entity_id = en.legal_entity_id
        left join {{ ref('fact_gp_reruns') }} as rr
            on
                e.payroll_event_id = rr.payroll_event_id
                and e.version = (rr.payroll_event_version - 1)
    where e.status = 'REJECTED'
)

select *
from payroll_rejected_events
where
    1 = 1
    and payroll_legal_entity_country_code = 'NL'
    and date_trunc(day, rejected_at) between current_date() - interval '1 DAY' and current_date()
/* Join with stg_deel_public__profile is duplicating rows for some cases
    because N profiles could have one user ID
*/
qualify row_number() over (partition by payroll_event_id, version order by job_title asc) = 1
