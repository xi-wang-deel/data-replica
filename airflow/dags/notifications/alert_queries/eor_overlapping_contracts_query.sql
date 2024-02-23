select
    employee_profile_id,
    first_contract_oid,
    second_contract_oid,
    is_true_overlap,
    is_termination_in_progress_or_completed
from analytics.dbt_eor.eor_overlapping_contracts
where is_resolved = false
order by is_true_overlap desc, is_termination_in_progress_or_completed