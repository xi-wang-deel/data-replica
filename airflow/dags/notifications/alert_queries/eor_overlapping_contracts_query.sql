select
    employee_profile_id,
    first_contract_oid,
    second_contract_oid,
    first_contract_start_at,
    first_contract_end_at,
    second_contract_start_at,
    second_contract_end_at,
    is_true_overlap,
    is_termination_in_progress_or_completed
from analytics.dbt_eor.eor_overlapping_contracts
where is_resolved = false
order by is_true_overlap desc, is_termination_in_progress_or_completed