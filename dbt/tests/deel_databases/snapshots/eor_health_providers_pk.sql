{{ config(
    enabled = false
) }}

select
    health_provider_id, 
    eor_id
from {{ ref('eor_health_providers_snapshot') }}
where dbt_valid_to is null
group by 1, 2
having count(*) > 1
