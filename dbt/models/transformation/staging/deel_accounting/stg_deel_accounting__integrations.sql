-- stg_deel_accounting__integrations.sql

{{ config(
    materialized = "view",
    schema = "deel_accounting",
    tags = ["hourly", "transform"]
) }}

with integration_activation as ( -- CTE for grabbing the first timestamp where an integration was updated to ready status (historical data present since 2022-11-21)
    select
        accounting_integration_id,
        updated_at as activated_at
    from {{ ref('deel_accounting__integrations_snapshot') }}
    where status = 'ready'
    qualify rank() over (partition by accounting_integration_id order by dbt_valid_from asc) = 1
),

final as (
    select
        -- Primary Key
        current_snapshot.accounting_integration_id as integration_id,

        -- Foreign Keys
        -- reference is deprecated
        coalesce(current_snapshot.creatorreference, current_snapshot.reference) as creator_profile_id,
        current_snapshot.organizationreference as organization_id,
        current_snapshot.legalentityreference as legal_entity_id,

        -- Strings
        current_snapshot.type,
        current_snapshot.status,
        'bookkeeping' as category,

        -- Timestamps
        current_snapshot.created_at,
        current_snapshot.updated_at,
        iff(
            current_snapshot._fivetran_deleted = true,
            coalesce(current_snapshot.deleted_at,current_snapshot._fivetran_synced),
            null
        ) as deleted_at,
        integration_activation.activated_at

    from {{ current_snapshot('deel_accounting__integrations_snapshot') }} current_snapshot
    left join integration_activation
        on current_snapshot.accounting_integration_id = integration_activation.accounting_integration_id
    -- excluding wrong prod data
    where creator_profile_id not in ('PENDING_OAUTH2_CREATION_FLOW', 'INTERNAL')
)

select *
from final
