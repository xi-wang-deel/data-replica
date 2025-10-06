-- alert_review_payroll_calendar_changes.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with change_requests as (
    select
        payroll_calendar_change_request_id,
        organization_id,
        legal_entity_id
    from {{ ref('stg_deel_public__payroll_calendar_change_requests') }}
),

calendar_changes as (
    select
        unique_key,
        created_at,
        payroll_calendar_change_request_id,
        payroll_calendar_change_id,
        reviewed_at,
        payroll_calendar_id,
        change_status
    from {{ ref('int_payroll_calendar_changes') }}
),

entities as (
    select
        payroll_legal_entity_id,
        legal_entity_name,
        country_code,
        entity_prm,
        entity_pim,
        pam_entity_ownership
    from {{ ref('dim_gp_entities_historical') }}
),

final as (
    select
        cr.legal_entity_id,
        gpe.legal_entity_name,
        gpe.country_code,
        gpe.pam_entity_ownership,
        gpe.entity_prm,
        gpe.entity_pim,
        cc.created_at as request_submitted_date,
        cc.payroll_calendar_id,
        count(distinct cc.unique_key) as total_changes_pending
    from entities as gpe
        left join change_requests as cr
            on gpe.payroll_legal_entity_id = cr.legal_entity_id
        left join calendar_changes as cc
            on cr.payroll_calendar_change_request_id = cc.payroll_calendar_change_request_id
    where
        cc.change_status in ('IN_PROGRESS', 'NOT_STARTED')
        and cc.created_at between current_timestamp - interval '66.5 hours' and current_timestamp - interval '65.5 hours'
    group by all
)

select *
from final
