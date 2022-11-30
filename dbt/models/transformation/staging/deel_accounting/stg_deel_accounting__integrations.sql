{{ config(
    materialized = "view",
    schema = "deel_accounting",
    tags = ["hourly", "transform"]
) }}

select
    -- Primary Key
    accounting_integration_id as integration_id,

    -- Foreign Keys
    -- reference is deprecated
    coalesce(creatorreference, reference) as creator_profile_id,
    organizationreference as organization_id,
    legalentityreference as legal_entity_id,

    -- Strings
    type,
    status,
    'bookkeeping' as category,

    -- Timestamps
    created_at,
    updated_at,
    iff(
        _fivetran_deleted = true,
        coalesce(deleted_at,_fivetran_synced),
        null
    ) as deleted_at

    --todo: add setup history
from {{ current_snapshot('deel_accounting__integrations_snapshot') }}
-- excluding wrong prod data
where creator_profile_id not in ('PENDING_OAUTH2_CREATION_FLOW', 'INTERNAL')
