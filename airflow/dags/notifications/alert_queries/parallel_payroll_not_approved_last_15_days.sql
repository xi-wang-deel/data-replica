select 
    pc.organization_id,
    o.name as client_name,
    pc.payroll_legal_entity_id,
    e.legal_entity_name,
    e.country_code,
    pc.payroll_cycle_reference,
    pc.cycle_start_date,
    pc.cycle_end_date,
    pc.first_payroll_submitted_at,
    pc.first_payroll_prm_uploaded_at,
    pc.first_payroll_published_at,
    pc.first_payroll_approved_at    

from analytics.dbt_payroll.fact_payroll_cycles pc
left join analytics.dbt_postgres_rds.dim_legal_entity e
on pc.payroll_legal_entity_id = e.legal_entity_id
left join analytics.dbt_postgres_rds.dim_organization o 
on pc.organization_id = o.organization_id
where pc.payroll_event_type = 'PARALLEL'
and pc.experience_type = 'GP'
and dateadd(day, 15, pc.first_payroll_submitted_at) <= current_date()
and pc.first_payroll_submitted_at >= dateadd(day, -30,current_date())
and pc.first_payroll_approved_at is null