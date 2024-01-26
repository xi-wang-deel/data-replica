-- zavyy_okrs.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zavyy',
    tags = ['zavyy']
) }}

-- Description:
-- This is the outbound KPI table that populates the data into Zavyy.
-- This pulls from intermediate tables.

with jira_issues as (
    select *
    from {{ ref('int_jira_deel__issues') }}
    where
        project_key in ('GSC', 'GOISD')
        and gsc_okr_type in ('SLA', 'Quality', 'QC', 'SLA-ONB')
        and created_at > '2023-11-06'
),

weekly_kpis as (
    select
        date_trunc('week', created_at) as created_at,
        max(iff(project_key = 'GSC' and gsc_okr_type = 'SLA', goisd_additional_score_1, null)) as bop_sla_trt_pct,
        max(iff(project_key = 'GSC' and gsc_okr_type = 'Quality', goisd_additional_score_1, null)) as bop_sla_quality_pct,
        max(iff(project_key = 'GOISD' and gsc_okr_type = 'QC', goisd_additional_score_1, null)) as onb_sla_qc_pct,
        max(iff(project_key = 'GOISD' and gsc_okr_type = 'SLA-ONB', goisd_additional_score_1, null)) as onb_sla_pct
        -- gsc_weekly_score
    from jira_issues
    group by 1
)

select *
from weekly_kpis
