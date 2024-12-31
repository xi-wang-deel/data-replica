select oj.*,
       c.legal_entity_id,
       c.legal_entity_name,
       c.cycle_id as payroll_event_id,
       pc.cycle_start_date,
       pc.cycle_end_date,
       pc.expected_payroll_publishing_date,
       pc.expected_payslips_published_date,
       pc.first_payslip_published_at
from transformation.stg_deel_payroll_control_center.stg_deel_payroll_control_center__task_overdue_justifications oj 
left join transformation.stg_deel_payroll_control_center.stg_deel_payroll_control_center__payroll_tracking_cycles c
on oj.tracking_cycle_id = c.pcc_payroll_tracking_cycles_id 
left join analytics.payroll.fact_payroll_cycles pc
on c.cycle_id = pc.payroll_event_id
where oj.created_at >= (current_date - INTERVAL '2 DAY')