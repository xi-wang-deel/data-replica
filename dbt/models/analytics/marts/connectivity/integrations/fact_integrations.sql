-- fact_integrations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with integrations as (

    select * from {{ ref('int_integrations_base') }}

),

accounting_first_sync as ( -- first sync of invoice or journal entry (GL)

    select
        integration_id,
        min(
            case
                when invoice_synced_at is not null then invoice_synced_at
                when is_gl = true and is_synced = true then sync_created_at
            end
        ) as accounting_first_sync_at
    from {{ ref('int_accounting_integration_syncs') }}
    where
        invoice_synced_at is not null
        or (is_gl = true and is_synced = true)
    group by 1

),

gp_legal_entities as (

    select
        integration_id,
        array_distinct(array_agg(legal_entity_id)) as gp_legal_entity_ids,
        array_size(gp_legal_entity_ids) as count_of_enabled_gp_entities
    from {{ ref('int_integration_syncs') }}
    where
        is_gp_resource
        and is_synced
    group by 1

),

first_invoice as ( -- org "start" proxy (first invoice due date)

    select
        organization_id,
        first_due_date as org_first_invoice_due_date
    from {{ ref('base_organization') }}
    where
        first_due_date is not null
        and first_due_date <= current_date()

),

first_accounting_activation as ( -- first activated accounting integration per org

    select
        integration_id,
        organization_id,
        true as is_first_accounting_activation
    from integrations
    where
        integration_category = 'accounting'
        and is_activated = true
    qualify row_number() over (
        partition by organization_id
        order by integration_activated_at
    ) = 1

),

final as (

    select
        -- IDs
        integrations.integration_base_id as pk,
        integrations.integration_id,
        integrations.organization_uuid,
        integrations.organization_id,
        gp_legal_entities.gp_legal_entity_ids,

        -- Strings
        integrations.integration_name,
        integrations.integration_category,
        integrations.integration_built_by,
        integrations.integration_managed_by,
        integrations.build_method,

        -- Numerics
        gp_legal_entities.count_of_enabled_gp_entities,

        -- Days from org start to this integration's activation
        case
            when
                integrations.integration_activated_at is not null
                and first_invoice.org_first_invoice_due_date is not null
                then greatest(
                    0,
                    datediff('day', first_invoice.org_first_invoice_due_date, integrations.integration_activated_at)
                )
        end as days_to_activation_from_first_invoice_due_date,

        -- Booleans
        integrations.is_activated,
        iff(gp_legal_entities.integration_id is not null, true, false) as is_gp_synced,
        iff(accounting_first_sync.accounting_first_sync_at <= integrations.integration_connected_at + interval '1 week', true, false)
            as is_accounting_first_sync_within_first_week_since_connected,
        iff(accounting_first_sync.accounting_first_sync_at <= integrations.integration_connected_at + interval '1 month', true, false)
            as is_accounting_first_sync_within_first_month_since_connected,

        -- helper flags
        iff(
            integrations.integration_activated_at is not null
            and first_invoice.org_first_invoice_due_date is not null
            and datediff('day', first_invoice.org_first_invoice_due_date, integrations.integration_activated_at) between 0 and 30,
            true, false
        ) as is_activated_within_30d_of_first_invoice_due_date,
        iff(
            integrations.integration_activated_at is not null
            and first_invoice.org_first_invoice_due_date is not null
            and datediff('day', first_invoice.org_first_invoice_due_date, integrations.integration_activated_at) between 0 and 90,
            true, false
        ) as is_activated_within_90d_of_first_invoice_due_date,

        iff(first_accounting_activation.is_first_accounting_activation, true, false) as is_first_accounting_activation_for_org,

        -- Dates
        first_invoice.org_first_invoice_due_date,

        -- Timestamps
        integrations.integration_created_at,
        integrations.integration_connected_at,
        integrations.integration_activated_at,
        integrations.integration_deleted_at,
        integrations.fivetran_synced_at,

        -- Semi-structured
        object_construct('accounting_first_sync_at', accounting_first_sync.accounting_first_sync_at) as integration_details

    from integrations
        left join accounting_first_sync
            on integrations.integration_id = accounting_first_sync.integration_id
        left join gp_legal_entities
            on integrations.integration_id = gp_legal_entities.integration_id
        left join first_invoice
            on integrations.organization_id = first_invoice.organization_id
        left join first_accounting_activation
            on integrations.integration_id = first_accounting_activation.integration_id

)

select * from final
