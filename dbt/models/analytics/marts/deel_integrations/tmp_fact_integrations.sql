-- tmp_fact_integrations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['hourly']
) }}

with integrations as (

    select * from {{ ref('int_integrations_base') }}

),

first_invoice as (

    select
        integration_id,
        min(invoice_synced_at) as first_invoice_synced_at
    from {{ ref('int_accounting_integration_syncs') }}
    where invoice_synced_at is not null
    group by 1

),

gp_legal_entities as (

    select
        integration_id,
        array_distinct(array_agg(legal_entity_id)) as gp_legal_entity_ids,
        array_size(gp_legal_entity_ids) as number_of_gp_legal_entities
    from {{ ref('int_hr_integration_syncs') }}
    where
        is_gp_resource
        and is_synced
    group by 1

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

        -- Numerics
        gp_legal_entities.number_of_gp_legal_entities,

        -- Booleans
        integrations.is_activated,
        iff(gp_legal_entities.number_of_gp_legal_entities > 0, true, false) as is_gp_synced,
        iff(first_invoice.first_invoice_synced_at <= integrations.integration_created_at + interval '1 week', true, false)
            as is_invoice_synced_within_first_week_since_created,

        -- Timestamps
        integrations.integration_created_at,
        integrations.integration_connected_at,
        integrations.integration_activated_at,
        integrations.integration_deleted_at,
        integrations.fivetran_synced_at,

        -- Semi-structured
        object_construct('first_invoice_synced_at', first_invoice.first_invoice_synced_at) as integration_details

    from integrations
        left join first_invoice
            on integrations.integration_id = first_invoice.integration_id
        left join gp_legal_entities
            on integrations.integration_id = gp_legal_entities.integration_id

)

select * from final
