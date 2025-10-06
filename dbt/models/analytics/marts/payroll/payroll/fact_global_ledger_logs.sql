-- fact_global_ledger_logs.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}


with logs as (
  select *
  from {{ ref('stg_deel_employment__global_ledger_logs') }}
),
log_details as (
  select *
  from {{ ref('stg_deel_employment__global_ledger_log_details') }}
),
cycles as (
  select *
  from {{ ref('stg_deel_employment__global_ledger_log_cycles') }}
),

final as (
select
  distinct
  -- IDs
  {{ dbt_utils.generate_surrogate_key(['l.global_ledger_log_id','ld.global_ledger_log_details_id']) }} as unique_key,
  l.global_ledger_log_id,
  l.payroll_legal_entity_id,
  l.global_ledger_report_template_id,
  cy.payroll_event_id,
  concat(cy.payroll_event_id, l.global_ledger_report_template_id) as global_ledger_report_key,

  --Strings
  l.type as global_ledger_log_type,
  l.run_mode,
  l.source,
  l.status as log_status,
  ld.reason as detail_reason,
  ld.reasoning as detail_reasoning,
    row_number() over (
    partition by cy.payroll_event_id, l.global_ledger_report_template_id
    order by l.created_at asc
  ) as log_attempt,

  -- Boolean
  case when log_attempt = 1 and l.status = 'SUCCESS' and l.run_mode = 'GENERATED' then true else false end as is_successfully_generated_on_1st_attempt,
  case when log_attempt = 1 and l.status = 'FAILED' and l.run_mode = 'GENERATED' then true else false end as is_failed_generated_on_1st_attempt,
  case when  l.status = 'SUCCESS' and l.run_mode = 'GENERATED' then true else false end as is_successfully_generated,

  --Timestamps
  l.created_at as log_created_at,
  l.updated_at as log_updated_at


from logs as l
left join log_details as ld
  on l.global_ledger_log_id = ld.global_ledger_log_id
inner join cycles as cy
  on l.global_ledger_log_id = cy.global_ledger_log_id
)

select * 
from final