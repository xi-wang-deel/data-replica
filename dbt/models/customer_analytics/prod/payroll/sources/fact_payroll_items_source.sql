-- fact_payroll_items_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_payroll',
    tags = ['ddd', 'daily'],
    enabled = False
    )
}}

with entities as (
    select
        le.legal_entity_id,
        le.public_id,
        le.organization_id,
        o.organization_uuid
    from {{ ref('stg_deel_public_stream__legalentities') }} as le
        inner join {{ ref('stg_deel_public_stream__organizations') }} as o
            on le.organization_id = o.organization_id
),

cycles as (
    select payroll_event_id
    from {{ ref('stg_deel_employments_stream__payroll_events') }}
    where action_state in ('PENDING_PACKAGE_APPROVAL', 'AWAITING_SELF_PAYMENT', 'AWAITING_GP_PAYMENT', 'COMPLETE')
),

items as (
    select
        g2n_report_item_id,
        contract_id,
        g2n_report_id,
        organization_id,
        data
    from {{ ref('stg_deel_public_stream__g2n_report_items') }}
    where
        organization_id in (select distinct organization_id from entities)
        and deleted_at is null
),

flattened as (
    select
        i.g2n_report_item_id,
        i.contract_id,
        i.g2n_report_id,
        i.organization_id,
        f.key::STRING as item_name,
        f.value::string as item_value
    from items as i,
        lateral flatten(input => data) f
),

g2n_reports as (
    select
        g2n.g2n_report_id,
        g2n.client_legal_entity_id,
        cycles.payroll_event_id,
        g2n.work_cycle_start,
        g2n.work_cycle_end,
        g2n.pay_date,
        g2n.legal_entity_payer,
        g2n.pay_group_name,
        g2n.legal_entity_payment_method

    from {{ ref('stg_deel_public_stream__g2n_report') }} as g2n
        inner join entities
            on g2n.client_legal_entity_id = entities.legal_entity_id
        inner join cycles
            on g2n.payroll_event_external_id = cycles.payroll_event_id
    where g2n.deleted_at is null
),

g2n_report_item_metadata as (
    select
        g2n_report_mapping_id,
        g2n_report_id,
        payroll_report_column_id,
        category_name,
        sub_category_name,
        label,
        unit_of_measure

    from {{ ref('stg_deel_public__g2n_report_mapping_snapshots') }}
    where
        included_in_g2n_report = true
        and unit_of_measure is not null
        and g2n_report_id in (select g2n_report_id from g2n_reports)
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['f.g2n_report_item_id', 'f.item_name']) }} as unique_key,
        f.g2n_report_item_id as g2n_report_item_id,
        f.g2n_report_id as g2n_report_id,
        c.contract_oid as contract_id,
        e.organization_uuid as organization_id,
        e.public_id as legal_entity_id,
        g2n.payroll_event_id,

        grim.category_name,
        grim.sub_category_name,
        grim.unit_of_measure,
        f.item_name,
        f.item_value

    from flattened as f
        inner join g2n_reports as g2n
            on f.g2n_report_id = g2n.g2n_report_id
        left join g2n_report_item_metadata as grim
            on
                grim.g2n_report_id = f.g2n_report_id
                and grim.label = f.item_name
        left join entities as e
            on g2n.client_legal_entity_id = e.legal_entity_id
        left join {{ ref('stg_deel_public_stream__contract') }} as c
            on f.contract_id = c.contract_id
)

select *
from final
