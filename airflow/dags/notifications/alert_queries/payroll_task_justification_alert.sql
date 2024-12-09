select *

from transformation.stg_deel_payroll_control_center.stg_deel_payroll_control_center__task_overdue_justifications
where created_at >= (current_date - INTERVAL '2 DAY')