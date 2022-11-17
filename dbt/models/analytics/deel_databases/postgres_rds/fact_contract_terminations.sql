{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hofy", "hourly", "transform"]
) }}

select
       contract_termination_id,
       description,
       initiated_by_side,
       termination_reason,
       trs.termination_reason_id,
       type as termination_type,
       frequency,
       initiated_by_profile_id,
       contract_id

from
    {{ active_snapshot('contract_termination_snapshot') }} as cts
left join {{ active_snapshot('termination_reason_snapshot') }} as trs
    on trs.termination_reason_id = cts.termination_reason_id
