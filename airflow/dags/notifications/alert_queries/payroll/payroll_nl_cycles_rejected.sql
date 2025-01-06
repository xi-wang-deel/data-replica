with payroll_rejected_events as (
    select
        en.legal_entity_name,
        e.payroll_event_id,
        concat('https://admin.deel.network/payroll/',lower(pc.experience_type),'/cycles/',pc.payroll_event_id) as cycle_link,
        pc.payroll_legal_entity_country_code,
        pc.payroll_legal_entity_id,
        pc.cycle_start_date,
        pc.cycle_end_date,
        e.version,
        e.status,
        e.rejected_by as rejected_by_user_id,
        e.rejected_at,
        e.rejection_reason,
        p.name as rejected_by_name,
        p.email,
        ide.job_title,
        coalesce(p.email ilike '%deel.com%', false) as was_rejected_by_deel
    from transformation.stg_deel_employment.stg_deel_employment__payroll_event_versions as e
        left join transformation.stg_deel_public.stg_deel_public__profile as p
            on e.rejected_by = p.user_id
        left join transformation.core.int_deel_employees as ide
            on p.profile_id = ide.deel_profile_id
        left join analytics.payroll.fact_payroll_cycles pc
            on e.payroll_event_id = pc.payroll_event_id
        left join analytics.core.dim_legal_entity en
            on en.legal_entity_id = pc.payroll_legal_entity_id
    where e.status = 'REJECTED'
)

select  *
    from payroll_rejected_events
    where 1 = 1
    -- and was_rejected_by_deel = false
    and payroll_legal_entity_country_code = 'NL'
    and date_trunc(day, rejected_at) between current_date() - INTERVAL '1 DAY' and  current_date()
/* Join with stg_deel_public__profile is duplicating rows for some cases
    because N profiles could have one user ID
*/
qualify row_number() over (partition by PAYROLL_EVENT_ID, version order by job_title asc) = 1