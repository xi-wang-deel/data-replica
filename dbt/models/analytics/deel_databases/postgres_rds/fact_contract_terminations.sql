{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hofy", "hourly", "transform"]
) }}

-- ToDo: Remove this analytics version - introduce mart if needed that surface transformation layer

select
       cts.contract_termination_id,
       cts.description,
       cts.initiated_by_side,
       trs.termination_reason,
       trs.termination_reason_id,
       trs.type as termination_type,
       trs.frequency,
       cts.initiated_by_profile_id,
       cts.contract_id
from
    {{ active_snapshot('contract_termination_snapshot') }} as cts
left join {{ active_snapshot('termination_reason_snapshot') }} as trs
    on trs.termination_reason_id = cts.termination_reason_id
