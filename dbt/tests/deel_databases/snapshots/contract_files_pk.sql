{{ config(
    enabled = false
) }}


select
    contract_id, 
    contract_requirement_id
from {{ ref('contract_files_snapshot') }}
where dbt_valid_to is null
group by 1, 2
having count(*) > 1